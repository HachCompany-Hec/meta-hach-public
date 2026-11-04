FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# disable PAM, since it can slow down logins
do_install:append() {
    sed -i -e 's:UsePAM yes:UsePAM no:' ${D}${sysconfdir}/ssh/sshd_config
}

# The rootfs is read-only, so by default openssh generates host keys in /var/run/ssh on every boot, which makes
# clients refuse to connect. Keep them on the SD card instead; sshd_check_keys only generates them when missing.
OPENSSH_HOST_KEY_DIR_READONLY_CONFIG = "/opt/hach/data/misc/ssh"

SRC_URI += "file://sshdgenkeys-sd.conf"

do_install:append() {
    install -D -m 0644 ${UNPACKDIR}/sshdgenkeys-sd.conf ${D}${systemd_system_unitdir}/sshdgenkeys.service.d/10-sd-card.conf
}

FILES:${PN}-sshd += "${systemd_system_unitdir}/sshdgenkeys.service.d"
