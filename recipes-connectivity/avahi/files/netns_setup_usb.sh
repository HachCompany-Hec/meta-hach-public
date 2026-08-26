#!/bin/sh
echo "Setting up avahi_usb network namespace"

# Delete namespace and macvlan clone if they already exist (idempotent, e.g. on service restart)
ip netns delete avahi_usb 2>/dev/null
ip link delete avahi_usb0 2>/dev/null

# Create the namespace
ip netns add avahi_usb

# Create a macvlan clone of usb0 so avahi-daemon-usb gets its own genuine L2
# presence on the USB link, isolated in its own netns/mDNS multicast scope,
# without taking the real usb0 device away from nginx/mosquitto/blogic_app,
# which still need it directly in the root namespace for BYOD-over-USB access.
#
# Renaming the clone to "usb0" inside the namespace means avahi-daemon-usb.conf's
# allow-interfaces=usb0 works unchanged.
ip link add avahi_usb0 link usb0 type macvlan mode bridge
ip link set avahi_usb0 netns avahi_usb name usb0

ip netns exec avahi_usb ip link set lo up
ip netns exec avahi_usb ip link set usb0 up
