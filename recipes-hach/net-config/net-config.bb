DESCRIPTION = "Provides network configuration for the ethernet backplane."
LICENSE = "CLOSED"

FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

inherit systemd

RDEPENDS:${PN} += "ifplugd"

SRC_URI = "\
    file://udhcpd.conf \
    file://99-nm.rules \
    file://interfaces \
    file://dhcp-start \
    file://ifplugd@.service \
"

SYSTEMD_SERVICE:${PN} = "ifplugd@eth1.service"

do_install() {
    mkdir ${D}/etc
    install -m 0600 ${WORKDIR}/udhcpd.conf ${D}/etc/udhcpd.conf

    mkdir -p ${D}/etc/udev/rules.d
    install -m 0600 ${WORKDIR}/99-nm.rules ${D}/etc/udev/rules.d/99-nm.rules

    mkdir -p ${D}/etc/network
    install -m 0600 ${WORKDIR}/interfaces ${D}/etc/network/interfaces

    mkdir -p ${D}/etc/network/if-up.d
    install -m 0755 ${WORKDIR}/dhcp-start ${D}/etc/network/if-up.d/dhcp-start

    install -d ${D}${systemd_unitdir}/system
    install -m 0644 ${WORKDIR}/ifplugd@.service ${D}${systemd_unitdir}/system/
}

FILES:${PN} = "\
    /etc/udhcpd.conf \
    /etc/udev/rules.d/99-nm.rules \
    /etc/network/interfaces \
    /etc/network/if-up.d/dhcp-start \
    ${systemd_unitdir}/system/ifplugd@.service \
"
