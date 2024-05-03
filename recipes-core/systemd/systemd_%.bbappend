FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI += "\
    file://10-eth0.link \
    file://11-eth1.link \
    file://journald-persist.conf \
    file://var-log-journal.mount \
"

do_install:append () {
    install -D -m 0644 ${WORKDIR}/10-eth0.link ${D}${sysconfdir}/systemd/network/10-eth0.link
    install -D -m 0644 ${WORKDIR}/11-eth1.link ${D}${sysconfdir}/systemd/network/11-eth1.link

    # configure journald to store logs on sd card:
    install -D -m 0644 ${WORKDIR}/journald-persist.conf ${D}${sysconfdir}/systemd/journald.conf.d/10-journald-persist.conf
    install -D -m 0644 ${WORKDIR}/var-log-journal.mount ${D}${sysconfdir}/systemd/system/var-log-journal.mount
}

# remove systemd-networkd, since NetworkManager is used to manage networks, and it interferes with Docker networking.
PACKAGECONFIG:remove = " networkd"
