FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:r2101 = " file://usb-power.rules"
SRC_URI:append:r2102 = " file://usb-power.rules"
SRC_URI:append:r2103 = " file://usb-power.rules"
SRC_URI:append:r9861 = " file://usb-power.rules"

do_install:append:r2101 () {
    install -d ${D}${sysconfdir}/udev/rules.d
    install -m 0644 ${WORKDIR}/usb-power.rules ${D}${sysconfdir}/udev/rules.d/
}
do_install:append:r2102 () {
    install -d ${D}${sysconfdir}/udev/rules.d
    install -m 0644 ${WORKDIR}/usb-power.rules ${D}${sysconfdir}/udev/rules.d/
}
do_install:append:r2103 () {
    install -d ${D}${sysconfdir}/udev/rules.d
    install -m 0644 ${WORKDIR}/usb-power.rules ${D}${sysconfdir}/udev/rules.d/
}
do_install:append:r9861 () {
    install -d ${D}${sysconfdir}/udev/rules.d
    install -m 0644 ${WORKDIR}/usb-power.rules ${D}${sysconfdir}/udev/rules.d/
}
