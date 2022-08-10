FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:imx8mp-var-dart = " file://hach-tpm-dev.rules"

do_install:append:imx8mp-var-dart () {
        install -d ${D}${sysconfdir}/udev/rules.d
        install -m 0644 ${WORKDIR}/hach-tpm-dev.rules ${D}${sysconfdir}/udev/rules.d/
}
