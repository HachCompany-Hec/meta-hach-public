#!/usr/bin/env bash
# usb-role-switch-test.sh — USB CDC NCM role-switch stress test
#
# Tests two R2103 boards connected Type-C to Type-C.  Each cycle switches
# one device to host mode and the other to device mode, waits for the CDC
# NCM interface to enumerate, checks both dmesg streams for crashes, then
# reverses roles and repeats.
#
# Usage:
#   DEVICE_A=192.168.x.x DEVICE_B=192.168.x.x ./usb-role-switch-test.sh [cycles]
#
# Requirements:
#   - SSH key auth to both devices (no password prompt)
#   - Both devices have the DWC3 sysfs role-switch patch (patch 0008) and
#     PTN5150 sysfs role/reset patch (patch 0009) applied
#   - CDC NCM gadget configured on both devices (configfs or g_ncm module)
#
# The script discovers all sysfs paths dynamically at startup so it is not
# sensitive to kernel bus numbering.

set -euo pipefail

# ── Configuration ────────────────────────────────────────────────────────────

DEVICE_A="${DEVICE_A:-}"
DEVICE_B="${DEVICE_B:-}"
SSH_USER="${SSH_USER:-root}"
SSH_KEY="${SSH_KEY:-${HOME}/.ssh/id_rsa}"
CYCLES="${1:-50}"
SETTLE_SECS="${SETTLE_SECS:-1}"       # pause after writing role before reset
DISCONNECT_SECS="${DISCONNECT_SECS:-3}" # wait after CC drop before setting new role
USB_TIMEOUT="${USB_TIMEOUT:-15}"      # seconds to wait for USB enumeration
SSH_TIMEOUT="${SSH_TIMEOUT:-8}"       # SSH connect/alive timeout

# ── Colours ──────────────────────────────────────────────────────────────────

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

log()  { printf "${CYAN}[%s]${RESET} %s\n"  "$(date '+%H:%M:%S')" "$*"; }
ok()   { printf "${GREEN}[%s] ✓ %s${RESET}\n" "$(date '+%H:%M:%S')" "$*"; }
warn() { printf "${YELLOW}[%s] ⚠ %s${RESET}\n" "$(date '+%H:%M:%S')" "$*"; }
die()  { printf "${RED}[%s] ✗ %s${RESET}\n"  "$(date '+%H:%M:%S')" "$*" >&2; exit 1; }
fail() { printf "${RED}[%s] ✗ FAIL: %s${RESET}\n" "$(date '+%H:%M:%S')" "$*" >&2; }

# ── Argument validation ───────────────────────────────────────────────────────

[[ -n "$DEVICE_A" ]] || die "Set DEVICE_A=<ip>"
[[ -n "$DEVICE_B" ]] || die "Set DEVICE_B=<ip>"

# ── SSH helpers ───────────────────────────────────────────────────────────────

# ControlMaster sockets for persistent connections
SOCK_A="/tmp/usb-test-ssh-A-$$"
SOCK_B="/tmp/usb-test-ssh-B-$$"

SSH_OPTS=(
    -i "$SSH_KEY"
    -o StrictHostKeyChecking=no
    -o ConnectTimeout="$SSH_TIMEOUT"
    -o ServerAliveInterval=5
    -o ServerAliveCountMax=2
    -o BatchMode=yes
)

open_ssh_masters() {
    log "Opening SSH connections to A ($DEVICE_A) and B ($DEVICE_B)…"
    ssh "${SSH_OPTS[@]}" -o ControlMaster=yes -o ControlPath="$SOCK_A" \
        -o ControlPersist=yes -fN "${SSH_USER}@${DEVICE_A}"
    ssh "${SSH_OPTS[@]}" -o ControlMaster=yes -o ControlPath="$SOCK_B" \
        -o ControlPersist=yes -fN "${SSH_USER}@${DEVICE_B}"
    ok "SSH masters established"
}

close_ssh_masters() {
    ssh -O exit -o ControlPath="$SOCK_A" "${SSH_USER}@${DEVICE_A}" 2>/dev/null || true
    ssh -O exit -o ControlPath="$SOCK_B" "${SSH_USER}@${DEVICE_B}" 2>/dev/null || true
}

# Run a command on device A or B; returns non-zero on SSH error or cmd failure
run_a() { ssh "${SSH_OPTS[@]}" -o ControlPath="$SOCK_A" "${SSH_USER}@${DEVICE_A}" "$@"; }
run_b() { ssh "${SSH_OPTS[@]}" -o ControlPath="$SOCK_B" "${SSH_USER}@${DEVICE_B}" "$@"; }

# ── Sysfs path discovery ──────────────────────────────────────────────────────

# Discover the DWC3 USB role-switch sysfs path (returns just the directory,
# write "host"/"device"/"otg" to role file inside).
find_dwc3_role_path() {
    local dev="$1" runner="$2"
    local path
    # /sys/class/usb_role/ contains symlinks; glob is more reliable than find
    path=$($runner 'for d in /sys/class/usb_role/*/; do [ -f "${d}role" ] && echo "${d%/}" && break; done') \
        || true
    if [[ -z "$path" ]]; then
        die "[$dev] Could not find DWC3 role-switch sysfs path. Is patch 0008 applied?"
    fi
    echo "$path"
}

# Discover the PTN5150 sysfs directory (contains 'role' and 'reset' files).
find_ptn5150_path() {
    local dev="$1" runner="$2"
    local path
    # R2103/R2102: PTN5150 is at i2c address 0x1d; bus number varies by kernel enum
    path=$($runner \
        'for d in /sys/bus/i2c/devices/*1d; do [ -f "$d/reset" ] && echo "$d" && break; done') \
        || true
    if [[ -z "$path" ]]; then
        die "[$dev] Could not find PTN5150 sysfs path. Is patch 0009 applied?"
    fi
    echo "$path"
}

# ── Role switching ────────────────────────────────────────────────────────────

# Drop the USB session on both boards before switching roles.
# Mirrors what happens during a physical cable removal: CC lines go to DRP
# (floating), the USB session ends cleanly, then the new roles are applied
# against a quiescent controller — preventing the usb_ep_autoconfig failure
# (ENODEV / "failed to start g1") that occurs when the DWC3 role changes
# while a live USB session is still active.
disconnect_phase() {
    local dwc3_a="$1" ptn_a="$2" dwc3_b="$3" ptn_b="$4"
    # Reset both PTN5150s concurrently — CC lines drop to DRP, USB disconnects
    run_a "echo 1 > ${ptn_a}/reset" 2>/dev/null || true &
    run_b "echo 1 > ${ptn_b}/reset" 2>/dev/null || true &
    wait
    sleep "$DISCONNECT_SECS"
}

set_role() {
    local dev="$1" runner="$2" dwc3_path="$3" role="$4"
    $runner "echo '$role' > ${dwc3_path}/role" \
        || { warn "[$dev] Failed to write DWC3 role '$role'"; return 1; }
    sleep "$SETTLE_SECS"
}

# ── USB interface detection ───────────────────────────────────────────────────

# Wait until a USB-backed network interface appears on the host-mode device.
# Returns the interface name on stdout, or fails on timeout.
wait_for_usb_net() {
    local dev="$1" runner="$2"
    local deadline=$(( $(date +%s) + USB_TIMEOUT ))
    while (( $(date +%s) < deadline )); do
        local iface
        # Look for net interfaces whose device symlink contains "usb"
        iface=$($runner \
            'for d in /sys/class/net/*/device; do
               [ -L "$d" ] || continue
               target=$(readlink -f "$d")
               case "$target" in *usb*) basename "$(dirname "$d")"; break;; esac
             done' 2>/dev/null) || true
        if [[ -n "$iface" ]]; then
            echo "$iface"
            return 0
        fi
        sleep 1
    done
    return 1
}

# ── Dmesg crash detection ─────────────────────────────────────────────────────

CRASH_PATTERNS='Oops|BUG:|kernel BUG|WARNING:.*kobject|Internal error|Kernel panic|Unable to handle'

# Capture recent dmesg (since last mark) and check for crash patterns.
# $1=dev label  $2=runner  $3=dmesg output file
check_dmesg() {
    local dev="$1" runner="$2" outfile="$3"
    local snippet
    snippet=$($runner 'dmesg --since "1 minute ago" 2>/dev/null || dmesg | tail -200') \
        || { warn "[$dev] Could not read dmesg"; return 0; }
    echo "$snippet" >> "$outfile"
    if echo "$snippet" | grep -qE "$CRASH_PATTERNS"; then
        return 1
    fi
    return 0
}

# Background dmesg follower — writes to a file, printed at end on failure.
start_dmesg_follower() {
    local runner="$1" outfile="$2" sock="$3" host="$4"
    ssh "${SSH_OPTS[@]}" -o ControlPath="$sock" "${SSH_USER}@${host}" \
        'dmesg -w 2>/dev/null || dmesg -f' >> "$outfile" 2>/dev/null &
    echo $!
}

# ── Gadget activation ─────────────────────────────────────────────────────────

# The production gadget includes an ffs.mtp FunctionFS function that requires
# the umtprd daemon to be running and to have opened /dev/ffs-mtp/ep0 before
# the gadget can bind.  If umtprd has exited (which it does when the USB
# session drops during a manual role switch), ffs_func_bind returns -ENODEV
# immediately regardless of hardware state.
#
# Cable role switches "work" because umtprd stays alive across the cable
# disconnect/reconnect (its fd to the FFS remains open), so FFS_ACTIVE is
# preserved.  The script's manual switch resets the PTN5150, which drops the
# USB session, which causes umtprd to exit — FFS goes inactive.
#
# Fix: remove the ffs.mtp symlink from the config for the duration of the
# test so only NCM is bound.  NCM has no userspace liveness dependency.
# The MTP symlink is restored in cleanup().

# Gadget configfs path — both /sys/kernel/config and /tmp/cfg are valid mounts
# of the same configfs instance.
GADGET_CFG="/sys/kernel/config/usb_gadget/g1"
FFS_LINK="configs/c.1/ffs.mtp"

prepare_gadget_on() {
    local dev="$1" runner="$2"
    log "[$dev] Removing ffs.mtp from gadget config for test (NCM-only)…"
    $runner "
        # Unbind gadget before modifying config
        echo '' > '${GADGET_CFG}/UDC' 2>/dev/null || true
        # Remove ffs.mtp symlink (if present) so only NCM is in the config
        rm -f '${GADGET_CFG}/${FFS_LINK}' 2>/dev/null || true
        # Stop umtprd — it will be restored after the test
        systemctl stop umtprd.service 2>/dev/null || true
    " || { warn "[$dev] prepare_gadget_on had errors (continuing)"; return 0; }
}

restore_gadget_on() {
    local dev="$1" runner="$2"
    log "[$dev] Restoring ffs.mtp symlink and restarting umtprd…"
    $runner "
        # Unbind gadget before restoring symlink
        echo '' > '${GADGET_CFG}/UDC' 2>/dev/null || true
        # Restore ffs.mtp symlink into config
        ln -sf '../../../functions/ffs.mtp' '${GADGET_CFG}/${FFS_LINK}' 2>/dev/null || true
        # Switch to device mode and restart umtprd so it re-activates FFS
        echo device > /sys/class/usb_role/38100000.usb-role-switch/role 2>/dev/null || true
        systemctl restart umtprd.service 2>/dev/null || true
    " 2>/dev/null || true
}

# Bind the NCM-only gadget on a device-mode board.
ensure_gadget_active() {
    local dev="$1" runner="$2"
    $runner '
        udc=$(ls /sys/class/udc/ 2>/dev/null | head -1)
        [ -z "$udc" ] && exit 0
        current=$(cat /sys/kernel/config/usb_gadget/g1/UDC 2>/dev/null)
        [ -n "$current" ] && exit 0   # already bound
        echo "$udc" > /sys/kernel/config/usb_gadget/g1/UDC
    ' 2>/dev/null || true
}

# ── Summary tracking ──────────────────────────────────────────────────────────

PASS=0
FAIL=0
FAIL_CYCLES=()

DMESG_PID_A=""
DMESG_PID_B=""

# ── Main ──────────────────────────────────────────────────────────────────────

main() {
    printf "${BOLD}USB CDC NCM role-switch stress test${RESET}\n"
    printf "  Device A : %s\n" "$DEVICE_A"
    printf "  Device B : %s\n" "$DEVICE_B"
    printf "  Cycles   : %s\n\n" "$CYCLES"

    # Dmesg log files
    DMESG_A="/tmp/usb-test-dmesg-A-$$.log"
    DMESG_B="/tmp/usb-test-dmesg-B-$$.log"
    : > "$DMESG_A"; : > "$DMESG_B"

    trap cleanup EXIT INT TERM

    open_ssh_masters

    # Discover sysfs paths once
    log "Discovering sysfs paths…"
    DWC3_A=$(find_dwc3_role_path "A" run_a)
    DWC3_B=$(find_dwc3_role_path "B" run_b)
    PTN_A=$(find_ptn5150_path "A" run_a)
    PTN_B=$(find_ptn5150_path "B" run_b)
    log "  A DWC3 role : ${DWC3_A}/role"
    log "  A PTN5150   : ${PTN_A}/reset"
    log "  B DWC3 role : ${DWC3_B}/role"
    log "  B PTN5150   : ${PTN_B}/reset"

    # Remove ffs.mtp from configfs on both boards so gadget binds with NCM only.
    # umtprd is stopped and the symlink is restored in cleanup().
    log "Preparing NCM-only gadget config on both boards…"
    prepare_gadget_on "A" run_a
    prepare_gadget_on "B" run_b

    # Start background dmesg followers
    log "Starting dmesg monitors…"
    DMESG_PID_A=$(start_dmesg_follower run_a "$DMESG_A" "$SOCK_A" "$DEVICE_A")
    DMESG_PID_B=$(start_dmesg_follower run_b "$DMESG_B" "$SOCK_B" "$DEVICE_B")

    printf "\n"

    for (( cycle=1; cycle<=CYCLES; cycle++ )); do
        printf "${BOLD}── Cycle %d/%d ──${RESET}\n" "$cycle" "$CYCLES"
        local cycle_ok=true

        # ── Half A: A=host, B=device ──────────────────────────────────────

        log "[A=host B=device] Disconnecting USB before role switch…"
        disconnect_phase "$DWC3_A" "$PTN_A" "$DWC3_B" "$PTN_B"

        log "[A=host B=device] Setting roles…"
        if ! set_role "B" run_b "$DWC3_B" "device"; then
            fail "Cycle $cycle half-A: could not set B to device mode"
            cycle_ok=false
        fi
        ensure_gadget_active "B" run_b
        if ! set_role "A" run_a "$DWC3_A" "host"; then
            fail "Cycle $cycle half-A: could not set A to host mode"
            cycle_ok=false
        fi

        if $cycle_ok; then
            log "[A=host] Waiting for USB net interface on A…"
            if iface=$(wait_for_usb_net "A" run_a); then
                ok "[A=host] Interface '$iface' up on A"
            else
                fail "Cycle $cycle half-A: USB NCM interface did not appear on A within ${USB_TIMEOUT}s"
                cycle_ok=false
            fi
        fi

        # Check dmesg on both after half-A
        if ! check_dmesg "A" run_a "$DMESG_A"; then
            fail "Cycle $cycle half-A: crash/warning detected in A dmesg"
            cycle_ok=false
        fi
        if ! check_dmesg "B" run_b "$DMESG_B"; then
            fail "Cycle $cycle half-A: crash/warning detected in B dmesg"
            cycle_ok=false
        fi

        # ── Half B: A=device, B=host ──────────────────────────────────────

        log "[A=device B=host] Disconnecting USB before role switch…"
        disconnect_phase "$DWC3_A" "$PTN_A" "$DWC3_B" "$PTN_B"

        log "[A=device B=host] Setting roles…"
        if ! set_role "A" run_a "$DWC3_A" "device"; then
            fail "Cycle $cycle half-B: could not set A to device mode"
            cycle_ok=false
        fi
        ensure_gadget_active "A" run_a
        if ! set_role "B" run_b "$DWC3_B" "host"; then
            fail "Cycle $cycle half-B: could not set B to host mode"
            cycle_ok=false
        fi

        if $cycle_ok; then
            log "[B=host] Waiting for USB net interface on B…"
            if iface=$(wait_for_usb_net "B" run_b); then
                ok "[B=host] Interface '$iface' up on B"
            else
                fail "Cycle $cycle half-B: USB NCM interface did not appear on B within ${USB_TIMEOUT}s"
                cycle_ok=false
            fi
        fi

        # Check dmesg on both after half-B
        if ! check_dmesg "A" run_a "$DMESG_A"; then
            fail "Cycle $cycle half-B: crash/warning detected in A dmesg"
            cycle_ok=false
        fi
        if ! check_dmesg "B" run_b "$DMESG_B"; then
            fail "Cycle $cycle half-B: crash/warning detected in B dmesg"
            cycle_ok=false
        fi

        if $cycle_ok; then
            (( PASS++ )) || true
            ok "Cycle $cycle PASSED"
        else
            (( FAIL++ )) || true
            FAIL_CYCLES+=("$cycle")
            warn "Cycle $cycle FAILED — see dmesg logs for details"
            # On crash, SSH to device will likely stop responding soon; bail out
            if ! run_a true 2>/dev/null || ! run_b true 2>/dev/null; then
                die "One or both devices became unreachable (crash?). Aborting."
            fi
        fi
        printf "\n"
    done

    print_summary
}

print_summary() {
    local total=$(( PASS + FAIL ))
    printf "\n${BOLD}═══ Test Summary ═══${RESET}\n"
    printf "  Total cycles : %d\n" "$total"
    printf "  ${GREEN}Passed${RESET}       : %d\n" "$PASS"
    if (( FAIL > 0 )); then
        printf "  ${RED}Failed${RESET}       : %d  (cycles: %s)\n" \
            "$FAIL" "${FAIL_CYCLES[*]}"
        printf "\n  Dmesg logs:\n"
        printf "    A: %s\n" "$DMESG_A"
        printf "    B: %s\n" "$DMESG_B"
    else
        printf "  ${RED}Failed${RESET}       : 0\n"
        printf "\n${GREEN}${BOLD}All cycles passed.${RESET}\n"
    fi
}

cleanup() {
    trap - EXIT INT TERM

    [[ -n "$DMESG_PID_A" ]] && kill "$DMESG_PID_A" 2>/dev/null || true
    [[ -n "$DMESG_PID_B" ]] && kill "$DMESG_PID_B" 2>/dev/null || true
    restore_gadget_on "A" run_a 2>/dev/null || true
    restore_gadget_on "B" run_b 2>/dev/null || true
    close_ssh_masters
}

main "$@"
