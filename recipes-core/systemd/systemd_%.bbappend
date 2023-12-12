FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI += "\
    file://10-eth0.link \
    file://11-eth1.link \
"

do_install:append () {
    install -d ${D}${sysconfdir}/systemd/network
    install -m 0644 ${WORKDIR}/10-eth0.link ${D}${sysconfdir}/systemd/network/
    install -m 0644 ${WORKDIR}/11-eth1.link ${D}${sysconfdir}/systemd/network/
}

# remove systemd-networkd, since NetworkManager is used to manage networks,
# and it interferes with Docker networking.

PACKAGECONFIG:remove = " networkd"
