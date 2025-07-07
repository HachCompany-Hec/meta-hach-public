FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://avahi-daemon.conf \
            file://avahi-alias@.service \
            file://nm-handle-usb-alias"

# nm-handle-usb-alias requires bash, not having it here will trigger a Yocto QA issue
RDEPENDS:avahi-daemon += " bash"

# Add an mDNS alias for our devices that support a usb direct connection via a gadget driver.
# This is temporary and should be removed once we have the ability to allow the user to set a hostname via the screen.
SYSTEMD_SERVICE:${PN}-daemon:r2102-sw = "avahi-daemon.service avahi-alias@hach-usb-device.service"

do_install:append () {
    install -m 0755 ${WORKDIR}/avahi-daemon.conf ${D}${sysconfdir}/avahi

    # Install systemd domain alias service
    install -D -m 0644 "${WORKDIR}/avahi-alias@.service" "${D}${systemd_unitdir}/system/avahi-alias@.service"

    # Install NetworkManager dispatch script for updating restarting the alias unit when usb0 goes up
    install -D -m 0755 ${WORKDIR}/nm-handle-usb-alias ${D}${sysconfdir}/NetworkManager/dispatcher.d/nm-handle-usb-alias
}

FILES:avahi-daemon =+ "${systemd_unitdir}/system/avahi-alias@.service \
                       ${sysconfdir}/NetworkManager/dispatcher.d/nm-handle-usb-alias"
