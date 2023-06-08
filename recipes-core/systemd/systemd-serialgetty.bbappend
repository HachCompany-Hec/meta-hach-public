FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append:r2101 = " \
    file://disable-serialgetty.sh \
    file://disable-serialgetty.service \
"
SRC_URI:append:r2102 = " \
    file://disable-serialgetty.sh \
    file://disable-serialgetty.service \
"
SRC_URI:append:r2103 = " \
    file://disable-serialgetty.sh \
    file://disable-serialgetty.service \
"
SRC_URI:append:r9861 = " \
    file://disable-serialgetty.sh \
    file://disable-serialgetty.service \
"

FILES:${PN}:append:r2101 = " \
    ${systemd_unitdir}/system/* \
    ${sysconfdir}/systemd/system/* \
"
FILES:${PN}:append:r2102 = " \
    ${systemd_unitdir}/system/* \
    ${sysconfdir}/systemd/system/* \
"
FILES:${PN}:append:r2103 = " \
    ${systemd_unitdir}/system/* \
    ${sysconfdir}/systemd/system/* \
"
FILES:${PN}:append:r9861 = " \
    ${systemd_unitdir}/system/* \
    ${sysconfdir}/systemd/system/* \
"

do_install:append:r2101() {
    install -d ${D}${systemd_unitdir}/system
    install -d ${D}${sysconfdir}/systemd/system/sysinit.target.wants
    install -m 0644 ${WORKDIR}/disable-serialgetty.service ${D}${systemd_unitdir}/system
    install -m 0755 ${WORKDIR}/disable-serialgetty.sh ${D}${systemd_unitdir}/system

    ln -sf ${systemd_unitdir}/system/disable-serialgetty.service \
        ${D}${sysconfdir}/systemd/system/sysinit.target.wants/disable-serialgetty.service
}
do_install:append:r2102() {
    install -d ${D}${systemd_unitdir}/system
    install -d ${D}${sysconfdir}/systemd/system/sysinit.target.wants
    install -m 0644 ${WORKDIR}/disable-serialgetty.service ${D}${systemd_unitdir}/system
    install -m 0755 ${WORKDIR}/disable-serialgetty.sh ${D}${systemd_unitdir}/system

    ln -sf ${systemd_unitdir}/system/disable-serialgetty.service \
        ${D}${sysconfdir}/systemd/system/sysinit.target.wants/disable-serialgetty.service
}
do_install:append:r2103() {
    install -d ${D}${systemd_unitdir}/system
    install -d ${D}${sysconfdir}/systemd/system/sysinit.target.wants
    install -m 0644 ${WORKDIR}/disable-serialgetty.service ${D}${systemd_unitdir}/system
    install -m 0755 ${WORKDIR}/disable-serialgetty.sh ${D}${systemd_unitdir}/system

    ln -sf ${systemd_unitdir}/system/disable-serialgetty.service \
        ${D}${sysconfdir}/systemd/system/sysinit.target.wants/disable-serialgetty.service
}
do_install:append:r9861() {
    install -d ${D}${systemd_unitdir}/system
    install -d ${D}${sysconfdir}/systemd/system/sysinit.target.wants
    install -m 0644 ${WORKDIR}/disable-serialgetty.service ${D}${systemd_unitdir}/system
    install -m 0755 ${WORKDIR}/disable-serialgetty.sh ${D}${systemd_unitdir}/system

    ln -sf ${systemd_unitdir}/system/disable-serialgetty.service \
        ${D}${sysconfdir}/systemd/system/sysinit.target.wants/disable-serialgetty.service
}
