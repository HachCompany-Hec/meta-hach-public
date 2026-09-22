FILESEXTRAPATHS:prepend := "${THISDIR}/files/hach-common:"

SRC_URI:append:${MACHINE} = " file://usb-power.rules"

do_install:append:${MACHINE} () {
    install -d ${D}${sysconfdir}/udev/rules.d
    install -m 0644 ${UNPACKDIR}/usb-power.rules ${D}${sysconfdir}/udev/rules.d/
}
