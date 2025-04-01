FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI += "\
    file://10-eth0.link \
    file://11-eth1.link \
    file://journald-persist.conf \
    file://var-log-journal.mount \
    file://journald@sd.conf \
    file://coredump-sd.conf \
"

do_install:append () {
    install -D -m 0644 ${WORKDIR}/10-eth0.link ${D}${sysconfdir}/systemd/network/10-eth0.link
    install -D -m 0644 ${WORKDIR}/11-eth1.link ${D}${sysconfdir}/systemd/network/11-eth1.link

    # configure journald to store logs on sd card:
    install -D -m 0644 ${WORKDIR}/journald-persist.conf ${D}${sysconfdir}/systemd/journald.conf.d/10-journald-persist.conf
    install -D -m 0644 ${WORKDIR}/journald@sd.conf ${D}${sysconfdir}/systemd/journald@sd.conf
    install -D -m 0644 ${WORKDIR}/var-log-journal.mount ${D}${sysconfdir}/systemd/system/var-log-journal.mount

    # save core dumps to sd card. Note that you cannot configure the core dump location, hence the symlink.
    install -D -m 0644 ${WORKDIR}/coredump-sd.conf ${D}${sysconfdir}/systemd/coredump.conf.d/10-coredump.conf
    ln -sf /opt/hach/data/misc/coredumps ${D}${localstatedir}/lib/systemd/coredump
}

# This runs on first boot and sets a kernel argument in the u-boot environment that forces systemd to always use the same 
# machine-id. Without this argument, the board will have a different machine-id after every update (eg. swu), causing
# a new log to be created each time. If you update the bootloader (eg. with uuu) or clear the u-boot environment then 
# the board will generate a new machine-id.
#
# Note: According to systemd docs the machine ID should be kept secret for security reasons. It doesn't need to be on
# the TPM, but it shouldn't be sent to other devices on the network.
pkg_postinst_ontarget:${PN}(){
    fw_setenv kernelargs systemd.machine_id=$(cat /etc/machine-id)
}

# remove systemd-networkd, since NetworkManager is used to manage networks, and it interferes with Docker networking.
PACKAGECONFIG:remove = " networkd"
