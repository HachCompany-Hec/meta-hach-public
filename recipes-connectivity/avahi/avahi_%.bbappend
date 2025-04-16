FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://avahi-daemon.conf \
            file://avahi-alias@.service"

# Add an mDNS alias for our devices that support a usb direct connection via a gadget driver.
# This is temporary and should be removed once we have the ability to allow the user to set a hostname via the screen.
SYSTEMD_SERVICE:${PN}-daemon:r2102-sw = "avahi-daemon.service avahi-alias@hach-usb-device.service"

do_install:append () {
    install -m 0755 ${WORKDIR}/avahi-daemon.conf ${D}${sysconfdir}/avahi

    # Install systemd domain alias service
    install -D -m 0644 "${WORKDIR}/avahi-alias@.service" "${D}${systemd_unitdir}/system/avahi-alias@.service"
}

FILES:avahi-daemon =+ "${systemd_unitdir}/system/avahi-alias@.service"
