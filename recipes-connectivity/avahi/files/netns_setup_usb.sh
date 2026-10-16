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

# A macvlan clone gets its own MAC address, so the IPv6 link-local address it
# auto-configures (EUI-64, derived from its MAC) is *different* from the real
# usb0 interface's address in the root namespace. iptables (50-nginx.rules)
# only DNATs traffic arriving on the real usb0 to nginx's loopback listener, so
# if avahi-daemon-usb published its own (macvlan) address, clients resolving
# our hostname via mDNS would get an address nothing is listening on.
#
# To fix this, disable auto-published addresses in avahi-daemon-usb.conf
# (publish-addresses=no) and instead publish a static record, via a
# per-instance /etc/avahi/hosts file, that points our hostname at the *real*
# usb0 address. mDNS clients resolve the link-local address's scope from the
# interface the reply physically arrived on (the shared USB link), so this
# still works even though the reply is sent from the macvlan clone.
#
# usb0 may not have an address yet at this point (e.g. no cable connected at
# boot), so this only queues a non-blocking, waiting run of the update service: udev re-runs the same logic
# later via avahi-usb-hosts-update.service whenever usb0 is added or changes
# (see 90-usb0-avahi-hosts.rules), which is what actually picks up the address
# once it becomes available.
systemctl start --no-block avahi-usb-hosts-update.service || true

