FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# Enable running as a non-root user
# Bugfix for the recipe - with privdrop on, chrony should inherit the useradd class, but that does
# not appear to work correctly... just force it here.
inherit useradd
PACKAGECONFIG:append = " privdrop"

RDEPENDS:${PN}:append = "inotify-tools"

SRC_URI += " \
    file://chrony.conf \
    file://chrony.service \
"

do_install:append() {
    install -d ${D}${sysconfdir}/avahi/services
    install -m 0755 ${WORKDIR}/chrony.service ${D}${sysconfdir}/avahi/services/chrony.service
}
