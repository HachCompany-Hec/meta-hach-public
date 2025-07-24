FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://avahi-daemon.conf \
            file://avahi-daemon-usb.service \
            file://avahi-daemon-usb.conf"

# nm-handle-usb-alias requires bash, not having it here will trigger a Yocto QA issue
RDEPENDS:avahi-daemon += " bash"

# Add an mDNS alias for our devices that support a usb direct connection via a gadget driver.
# This is temporary and should be removed once we have the ability to allow the user to set a hostname via the screen.
SYSTEMD_SERVICE:${PN}-daemon:r2102-sw = "avahi-daemon.service avahi-daemon-usb.service"

do_install:append () {
    install -m 0755 ${WORKDIR}/avahi-daemon.conf ${D}${sysconfdir}/avahi

    # Install systemd avahi unit file for usb only
    install -D -m 0644 "${WORKDIR}/avahi-daemon-usb.service" "${D}${systemd_unitdir}/system/avahi-daemon-usb.service"

    # Install usb only avahi conf file
    install -D -m 0644 "${WORKDIR}/avahi-daemon-usb.conf" "${D}${sysconfdir}/avahi/avahi-daemon-usb.conf"
}

FILES:avahi-daemon =+ "${systemd_unitdir}/system/avahi-daemon-usb.service \
                       ${sysconfdir}/avahi/avahi-daemon-usb.conf"
