FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# Enable running as a non-root user
# Bugfix for the recipe - with privdrop on, chrony should inherit the useradd class, but that does
# not appear to work correctly... just force it here.
inherit useradd
PACKAGECONFIG:append = " libcap privdrop"

SRC_URI += " \
    file://chrony.conf \
    file://chrony.service \
"

FILES:${PN} += "/etc/avahi/services/crhony.service"

do_install:append() {
    install -d ${D}${sysconfdir}/avahi/services
    install -m 0755 ${WORKDIR}/chrony.service ${D}${sysconfdir}/avahi/services/chrony.service
}
