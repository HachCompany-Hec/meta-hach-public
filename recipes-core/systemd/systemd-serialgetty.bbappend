FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append = " \
    file://disable-serialgetty.sh \
    file://disable-serialgetty.service \
"

FILES:${PN}:append = " \
    ${systemd_unitdir}/system/* \
    ${sysconfdir}/systemd/system/* \
"

do_install:append() {
    install -d ${D}${systemd_unitdir}/system
    install -d ${D}${sysconfdir}/systemd/system/sysinit.target.wants
    install -m 0644 ${UNPACKDIR}/disable-serialgetty.service ${D}${systemd_unitdir}/system
    install -m 0755 ${UNPACKDIR}/disable-serialgetty.sh ${D}${systemd_unitdir}/system

    ln -sf ${systemd_unitdir}/system/disable-serialgetty.service \
        ${D}${sysconfdir}/systemd/system/sysinit.target.wants/disable-serialgetty.service
}
