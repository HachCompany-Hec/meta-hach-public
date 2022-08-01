FILESEXTRAPATHS_prepend := "${THISDIR}/${BPN}:"

SRC_URI += " \
    file://custom-aliases.sh \
"

do_install_append() {
    install -d ${D}${sysconfdir}/profile.d
    install -m 0755 ${WORKDIR}/custom-aliases.sh ${D}${sysconfdir}/profile.d/
}
