FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://avahi-daemon.conf \
            file://avahi-daemon-usb.service \
            file://avahi-daemon-usb.conf \
            file://netns_setup_usb.sh \
            file://netns_setup_usb.service \
            file://avahi-daemon-wait-for-bridge.conf"

# nm-handle-usb-alias requires bash, not having it here will trigger a Yocto QA issue
RDEPENDS:avahi-daemon += " bash"

# netns_setup_usb.sh requires iproute2 (ip netns/ip link macvlan) to isolate avahi-daemon-usb
RDEPENDS:avahi-daemon += " iproute2"

# Add an mDNS alias for our devices that support a usb direct connection via a gadget driver.
# This is temporary and should be removed once we have the ability to allow the user to set a hostname via the screen.
SYSTEMD_SERVICE:${PN}-daemon:r2102-sw = "avahi-daemon.service avahi-daemon-usb.service"

do_install:append () {
    install -m 0755 ${WORKDIR}/avahi-daemon.conf ${D}${sysconfdir}/avahi

    # Install systemd avahi unit file for usb only
    install -D -m 0644 "${WORKDIR}/avahi-daemon-usb.service" "${D}${systemd_unitdir}/system/avahi-daemon-usb.service"

    # Install usb only avahi conf file
    install -D -m 0644 "${WORKDIR}/avahi-daemon-usb.conf" "${D}${sysconfdir}/avahi/avahi-daemon-usb.conf"

    # Install the network namespace setup script/service that isolates avahi-daemon-usb
    # (via a macvlan clone of usb0) from the main avahi-daemon's mDNS multicast group.
    install -d "${D}/opt/hach/bin"
    install -m 0755 "${WORKDIR}/netns_setup_usb.sh" "${D}/opt/hach/bin/netns_setup_usb.sh"
    install -D -m 0644 "${WORKDIR}/netns_setup_usb.service" "${D}${systemd_unitdir}/system/netns_setup_usb.service"

    # Install a drop-in ordering avahi-daemon after if_cdi_bridge.service, with a
    # settle delay, to avoid a boot-time false hostname-conflict race (see HEC ticket
    # / comment in the drop-in file for details).
    install -d "${D}${systemd_unitdir}/system/avahi-daemon.service.d"
    install -m 0644 "${WORKDIR}/avahi-daemon-wait-for-bridge.conf" \
        "${D}${systemd_unitdir}/system/avahi-daemon.service.d/avahi-daemon-wait-for-bridge.conf"
}

FILES:avahi-daemon =+ "${systemd_unitdir}/system/avahi-daemon-usb.service \
                       ${systemd_unitdir}/system/netns_setup_usb.service \
                       ${systemd_unitdir}/system/avahi-daemon.service.d/avahi-daemon-wait-for-bridge.conf \
                       ${sysconfdir}/avahi/avahi-daemon-usb.conf \
                       /opt/hach/bin/netns_setup_usb.sh"
