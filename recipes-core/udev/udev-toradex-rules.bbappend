FILESEXTRAPATHS_prepend := "${THISDIR}/files:"

SRC_URI_append = " \
    file://99-exculdeEth1FromNM.rules \
"

do_install_append () {
    install -m 0644 ${WORKDIR}/99-exculdeEth1FromNM.rules ${D}${sysconfdir}/udev/rules.d/
}
