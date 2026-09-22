# Addition of 99-qemu-device-default-timeout.conf is needed for QEMU as the time taken for formatSD to finish is decently
# longer for QEMU. The previous default was 1 minute and 30 seconds and the format was not finished in time resulting in
# cascading dependency failures.

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append:qemuall = " file://99-qemu-device-default-timeout.conf"

do_install:append:qemuall() {
    install -d ${D}${sysconfdir}/systemd/system.conf.d
    install -m 0644 ${UNPACKDIR}/99-qemu-device-default-timeout.conf ${D}${sysconfdir}/systemd/system.conf.d/
}

FILES:${PN}:append:qemuall = " \
    ${sysconfdir}/systemd/system.conf.d/99-qemu-device-default-timeout.conf \
"