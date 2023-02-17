FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

SRC_URI += "\
    file://Verizon.nmconnection \
    file://ATT.nmconnection \
"

# Depend on libedit as it has a more friendly license than readline (GPLv3)
DEPENDS += "libedit"

PACKAGECONFIG:append = " modemmanager ppp"

do_install:append() {

    install -m 0600 ${WORKDIR}/Verizon.nmconnection ${D}${sysconfdir}/NetworkManager/system-connections/
    install -m 0600 ${WORKDIR}/ATT.nmconnection ${D}${sysconfdir}/NetworkManager/system-connections/
}
