FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://var-fw-env-autofix-no-disable.conf"

do_install:append() {
    install -Dm 0644 ${UNPACKDIR}/var-fw-env-autofix-no-disable.conf \
        ${D}${systemd_unitdir}/system/var-fw-env-autofix.service.d/no-disable.conf
}

FILES:${PN} += "${systemd_unitdir}/system/var-fw-env-autofix.service.d/no-disable.conf"
