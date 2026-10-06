#!/bin/sh
# Generates the self-signed TLS certificate/key and NLA-NTLM credential database used by Weston's
# RDP screen-share backend (see weston-init.bbappend's weston.ini changes). This feature mirrors
# the device's live physical display to a remote RDP client (Microsoft Remote Desktop, xfreerdp,
# etc.) for internal support/diagnostics use. It's only reachable on the local network and carries
# no sensitive data of its own, so a single fixed username/password baked in here - rather than a
# unique per-device identity - is sufficient.
set -eu

KEYDIR=/etc/freerdp/keys
USERNAME=hach
PASSWORD=hach123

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
