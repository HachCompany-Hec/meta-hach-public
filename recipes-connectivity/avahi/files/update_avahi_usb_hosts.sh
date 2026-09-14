#!/bin/sh
# Regenerate the static hosts file bind-mounted over /etc/avahi/hosts inside
# avahi-daemon-usb's mount namespace (see BindReadOnlyPaths= in
# avahi-daemon-usb.service), so our USB-only hostname resolves to the real
# usb0 interface's current address rather than the isolated macvlan clone's
# own (unreachable) address. See netns_setup_usb.sh for why the macvlan
# clone's own address doesn't work.
#
# Called both by netns_setup_usb.sh (once, at boot) and by
# avahi-usb-hosts-update.service (triggered by udev whenever usb0 is added or
# changes, e.g. a USB cable is plugged in after boot). usb0 may not have an
# address yet the one time netns_setup_usb.service runs, so this script needs
# to be able to re-run later and pick up the address whenever it appears.

STATIC_HOSTS_FILE=/run/avahi-daemon-usb.hosts

# Nothing to do until the isolated netns/macvlan clone has actually been set up.
[ -e /run/netns/avahi_usb ] || exit 0

AVAHI_USB_HOSTNAME="$(sed -n 's/^host-name=//p' /etc/avahi/avahi-daemon-usb.conf | head -n1)"
REAL_ADDR="$(ip -6 -o addr show dev usb0 scope link 2>/dev/null | grep -v tentative | awk '{print $4}' | cut -d/ -f1 | head -n1)"

if [ -z "$REAL_ADDR" ] || [ -z "$AVAHI_USB_HOSTNAME" ]; then
    # usb0 doesn't have a usable address yet (e.g. cable not connected). Leave
    # whatever is there alone; we'll be invoked again by udev once it does.
    exit 0
fi

NEW_ENTRY="$REAL_ADDR $AVAHI_USB_HOSTNAME.local"
OLD_ENTRY="$(cat "$STATIC_HOSTS_FILE" 2>/dev/null)"

[ "$OLD_ENTRY" = "$NEW_ENTRY" ] && exit 0

echo "$NEW_ENTRY" > "$STATIC_HOSTS_FILE"

# If avahi-daemon-usb is already running (i.e. this isn't the initial
# boot-time call from netns_setup_usb.sh, before avahi-daemon-usb has
# started), restart it so it re-reads the updated hosts file. If it isn't
# running yet, it will pick up the file we just wrote when it starts normally.
if systemctl is-active --quiet avahi-daemon-usb.service; then
    systemctl restart avahi-daemon-usb.service
fi
