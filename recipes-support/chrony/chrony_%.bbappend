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

    # this command will wait for chrony to create the unix socket for IPC, then adjust permissions so cdi_mgr can access
    # the socket
    START_POST_CMD="/bin/sh -c \"test -S /var/run/chrony/chronyd.sock || inotifywait -e create --include chronyd.sock -qq /var/run/chrony/ \\&\\& chown :cdi_mgr /var/run/chrony/chronyd.sock \\&\\& chmod g+w /var/run/chrony/chronyd.sock\""

    # set up permissions so our blogic process can write to the chronyd socket
    sed -r -i 's,^ExecStart=.*$,\0\rExecStartPost='"${START_POST_CMD}," ${D}${systemd_unitdir}/system/chronyd.service
}
