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
    file://0001-ipv6-ll.patch \
"

do_install:append() {
    install -d ${D}${sysconfdir}/avahi/services
    install -m 0755 ${WORKDIR}/chrony.service ${D}${sysconfdir}/avahi/services/chrony.service

    # This command will wait for chrony to create the unix socket for IPC, then adjust permissions so cdi_mgr can access
    # the socket. First, it checks if chronyd.sock exists, and if it doesn't it uses inotify to wait for it to be
    # created. Then it run chown to set the directory group ownership to cdi_mgr and chmod to give the group write
    # access.
    START_POST_CMD="/bin/sh -c \"test -S /var/run/chrony/chronyd.sock || inotifywait -e create --include chronyd.sock -qq /var/run/chrony/ \\&\\& chown -R :cdi_mgr /var/run/chrony \\&\\& chmod -R g+w /var/run/chrony\""

    # Set up permissions so our blogic process can write to the chronyd socket. This sed command adds an ExecStartPost
    # line to the systemd unit file (immediately after the existing ExecStart line) that runs the $START_POST_CMD line
    # above.
    sed -r -i 's,^ExecStart=.*$,\0\rExecStartPost='"${START_POST_CMD}," ${D}${systemd_unitdir}/system/chronyd.service
}
