FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "\
    file://leases.cfg \
    file://head.cfg \
"
# Disallow busybox-syslog service to start as we are using systemd-journald to handle logging.
SYSTEMD_AUTO_ENABLE:${PN}-syslog = "disable"
