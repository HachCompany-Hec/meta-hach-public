FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://avahi-daemon.conf \
            file://avahi-daemon-usb.service \
            file://avahi-daemon-usb.conf \
            file://netns_setup_usb.sh \
            file://netns_setup_usb.service \
            file://update_avahi_usb_hosts.sh \
            file://avahi-usb-hosts-update.service \
            file://90-usb0-avahi-hosts.rules \
            file://avahi-conflict-watchdog.sh \
            file://avahi-conflict-watchdog.service \
            file://avahi-daemon-start-watchdog.conf"

# nm-handle-usb-alias requires bash, not having it here will trigger a Yocto QA issue
RDEPENDS:avahi-daemon += " bash"

# netns_setup_usb.sh requires iproute2 (ip netns/ip link macvlan) to isolate avahi-daemon-usb
RDEPENDS:avahi-daemon += " iproute2"

# Add an mDNS alias for our devices that support a usb direct connection via a gadget driver.
# This is temporary and should be removed once we have the ability to allow the user to set a hostname via the screen.
SYSTEMD_SERVICE:${PN}-daemon:r2102-sw = "avahi-daemon.service avahi-daemon-usb.service"

do_install:append () {
    install -m 0755 ${UNPACKDIR}/avahi-daemon.conf ${D}${sysconfdir}/avahi

    # Install systemd avahi unit file for usb only
    install -D -m 0644 "${UNPACKDIR}/avahi-daemon-usb.service" "${D}${systemd_unitdir}/system/avahi-daemon-usb.service"

    # Install usb only avahi conf file
    install -D -m 0644 "${UNPACKDIR}/avahi-daemon-usb.conf" "${D}${sysconfdir}/avahi/avahi-daemon-usb.conf"

    # Install the network namespace setup script/service that isolates avahi-daemon-usb
    # (via a macvlan clone of usb0) from the main avahi-daemon's mDNS multicast group.
    install -d "${D}/opt/hach/bin"
    install -m 0755 "${UNPACKDIR}/netns_setup_usb.sh" "${D}/opt/hach/bin/netns_setup_usb.sh"
    install -D -m 0644 "${UNPACKDIR}/netns_setup_usb.service" "${D}${systemd_unitdir}/system/netns_setup_usb.service"

    # Install the script (and its udev-triggered service/rule) that keeps
    # avahi-daemon-usb's static hosts entry pointing at usb0's current
    # address. netns_setup_usb.service only runs once at boot and may run
    # before usb0 has a carrier/address (e.g. no USB cable connected yet), so
    # udev re-invokes this logic whenever usb0 is later added or changes.
    install -m 0755 "${UNPACKDIR}/update_avahi_usb_hosts.sh" "${D}/opt/hach/bin/update_avahi_usb_hosts.sh"
    install -D -m 0644 "${UNPACKDIR}/avahi-usb-hosts-update.service" "${D}${systemd_unitdir}/system/avahi-usb-hosts-update.service"
    install -D -m 0644 "${UNPACKDIR}/90-usb0-avahi-hosts.rules" "${D}${sysconfdir}/udev/rules.d/90-usb0-avahi-hosts.rules"

    # Install a watchdog that restarts avahi-daemon whenever it logs a
    # "Host name conflict" mangled-hostname message. This works around a
    # known, still-open upstream avahi bug
    # (https://github.com/avahi/avahi/issues/117): avahi can withdraw an
    # address record (e.g. an IPv6 link-local address, when a global address
    # arrives via SLAAC on if_pri) right as its own outgoing mDNS probe for
    # that address is looped back by the kernel's own multicast loopback,
    # causing avahi to mistake its own looped-back probe for a real external
    # conflict and permanently mangle its hostname with a "-2"/"-3"/...
    # suffix. avahi-daemon does not persist the mangled hostname anywhere, so
    # a plain restart is sufficient to recover.
    #
    # The watchdog is bound directly to avahi-daemon.service (via a
    # Wants=/BindsTo= pair) rather than multi-user.target, because
    # avahi-daemon is socket-activated and can start well before
    # multi-user.target is reached; a multi-user.target-gated watchdog can
    # miss a conflict that occurs in that early window.
    install -d "${D}/opt/hach/bin"
    install -m 0755 "${UNPACKDIR}/avahi-conflict-watchdog.sh" "${D}/opt/hach/bin/avahi-conflict-watchdog.sh"
    install -D -m 0644 "${UNPACKDIR}/avahi-conflict-watchdog.service" \
        "${D}${systemd_unitdir}/system/avahi-conflict-watchdog.service"
    install -d "${D}${systemd_unitdir}/system/avahi-daemon.service.d"
    install -m 0644 "${UNPACKDIR}/avahi-daemon-start-watchdog.conf" \
        "${D}${systemd_unitdir}/system/avahi-daemon.service.d/avahi-daemon-start-watchdog.conf"
}

FILES:avahi-daemon =+ "${systemd_unitdir}/system/avahi-daemon-usb.service \
                       ${systemd_unitdir}/system/netns_setup_usb.service \
                       ${systemd_unitdir}/system/avahi-usb-hosts-update.service \
                       ${systemd_unitdir}/system/avahi-conflict-watchdog.service \
                       ${systemd_unitdir}/system/avahi-daemon.service.d/avahi-daemon-start-watchdog.conf \
                       ${sysconfdir}/avahi/avahi-daemon-usb.conf \
                       ${sysconfdir}/udev/rules.d/90-usb0-avahi-hosts.rules \
                       /opt/hach/bin/netns_setup_usb.sh \
                       /opt/hach/bin/update_avahi_usb_hosts.sh \
                       /opt/hach/bin/avahi-conflict-watchdog.sh"
