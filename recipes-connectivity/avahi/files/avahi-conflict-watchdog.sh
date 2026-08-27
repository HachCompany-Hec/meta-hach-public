#!/bin/sh
# Watches the avahi-daemon journal for the mangled-hostname conflict message
# ("Host name conflict, retrying with <hostname>-N") and restarts
# avahi-daemon.service whenever it appears, so avahi re-announces under the
# correct (un-suffixed) hostname.
#
# This works around a known, still-open upstream avahi bug
# (https://github.com/avahi/avahi/issues/117): avahi can withdraw an address
# record (e.g. an IPv6 link-local address, when a global address arrives via
# SLAAC) right as its own outgoing mDNS probe for that address is looped back
# by the kernel's own multicast loopback. Since the record was already
# withdrawn internally, avahi no longer recognises the looped-back probe as
# its own and mistakes it for a real external conflict, permanently mangling
# its hostname with a "-2"/"-3"/... suffix until manually restarted.
#
# avahi-daemon does not persist the mangled hostname anywhere; it recomputes
# it from the system hostname on every start, so a plain restart is
# sufficient to recover - no separate hostname-reset step is needed.

set -eu

SERVICE=avahi-daemon.service
COOLDOWN=5   # seconds to wait before restarting, and minimum gap between restarts,
             # to avoid a tight restart loop if multiple conflict lines arrive in a burst
last_restart=0

exec journalctl -f -u "$SERVICE" -o cat | while IFS= read -r line; do
    case "$line" in
        *"Host name conflict, retrying with"*)
            now=$(date +%s)
            elapsed=$(( now - last_restart ))
            if [ "$elapsed" -lt "$COOLDOWN" ]; then
                continue
            fi
            echo "$(date '+%Y-%m-%d %H:%M:%S') avahi-conflict-watchdog: detected mangled hostname conflict, restarting $SERVICE" >&2
            sleep "$COOLDOWN"
            systemctl restart "$SERVICE" || true
            last_restart=$(date +%s)
            ;;
    esac
done
