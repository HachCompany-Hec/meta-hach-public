FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:qemuall += "file://99-qemu-device-default-timeout.conf"

FILES:${PN}:append:qemuall = "${sysconfdir}/systemd/system.conf.d/99-qemu-device-default-timeout.conf"

do_install:append:qemuall() {
    install -d ${D}${sysconfdir}/systemd/system.conf.d
    install -m 0644 ${WORKDIR}/99-qemu-device-default-timeout.conf ${D}${sysconfdir}/systemd/system.conf.d/
}