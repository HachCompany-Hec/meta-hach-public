FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://avahi-daemon.conf"

do_install:append () {
    install -m 0755 ${WORKDIR}/avahi-daemon.conf ${D}${sysconfdir}/avahi
}
