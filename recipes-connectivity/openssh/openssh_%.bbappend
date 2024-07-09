FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI += "file://CVE-2024-6387.patch"

# disable PAM, since it can slow down logins
do_install:append() {
    sed -i -e 's:UsePAM yes:UsePAM no:' ${D}${sysconfdir}/ssh/sshd_config
}
