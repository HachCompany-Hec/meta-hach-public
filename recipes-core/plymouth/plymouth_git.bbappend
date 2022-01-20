FILESEXTRAPATHS_prepend := "${THISDIR}/files:"

SRC_URI += " \
    file://hach-logo.png \
"

do_install_append () {
    install -m 0644 ${WORKDIR}/hach-logo.png ${D}${datadir}/plymouth/themes/spinner/watermark.png
}
