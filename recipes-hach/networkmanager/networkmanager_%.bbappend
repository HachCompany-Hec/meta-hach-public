FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

# Depend on libedit as it has a more friendly license than readline (GPLv3)
DEPENDS += "libedit"

# Activate Model Manager & PPP for cellular connectivity.
PACKAGECONFIG:append = " modemmanager ppp"
