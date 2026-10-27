#!/bin/sh
# Generates the self-signed TLS certificate/key and NLA-NTLM credential database used by Weston's
# RDP screen-share backend (see weston-init.bbappend's weston.ini changes). This feature mirrors
# the device's live physical display to a remote RDP client (Microsoft Remote Desktop, xfreerdp,
# etc.) for internal support/diagnostics use. It's only reachable on the local network and carries
# no sensitive data of its own, so a single fixed username/password baked in here - rather than a
# unique per-device identity - is sufficient.
set -eu

KEYDIR=/etc/freerdp/keys
# /etc is read-only, so KEYDIR is a bind mount of a writable directory: the SD card, so the keys
# (and the TLS fingerprint clients have accepted) survive reboots and rootfs updates, or tmpfs if
# the SD card never shows up.
DATA_DIR=/opt/hach/data
STORE=$DATA_DIR/misc/freerdp
USERNAME=hach
PASSWORD=hach123

if mountpoint -q "$DATA_DIR"; then
    mkdir -p "$STORE"
else
    STORE=/run/hec-rdp-keygen
    mkdir -p "$STORE"
    logger -p user.warning -t hec-rdp-keygen "$DATA_DIR not mounted, RDP keys will not persist."
fi
chmod 0700 "$STORE"
mountpoint -q "$KEYDIR" || mount --bind "$STORE" "$KEYDIR"

# Compared against the generated files themselves, not a marker file, so a rootfs replaced by an
# update - or a boot that got cut off before this ran - is simply retried on the next boot.
if [ -s "$KEYDIR/server.crt" ] && [ -s "$KEYDIR/server.key" ] && [ -s "$KEYDIR/nla.ntlm" ]; then
    exit 0
fi

mkdir -p "$KEYDIR"
winpr-makecert -rdp -silent -n server -path "$KEYDIR"
winpr-hash -u "$USERNAME" -p "$PASSWORD" -f sam > "$KEYDIR/nla.ntlm"
chmod 0600 "$KEYDIR/server.key" "$KEYDIR/nla.ntlm"
logger -p user.warning -t hec-rdp-keygen "Generated RDP screen-share TLS cert/key and NLA credentials."
