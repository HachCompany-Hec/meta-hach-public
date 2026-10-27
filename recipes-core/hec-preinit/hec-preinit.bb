SUMMARY = "Mounts a tmpfs overlay over the read-only rootfs before systemd starts"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://hec-preinit.sh"

HEC_ROOT_TMPFS_SIZE ?= "50%"

RDEPENDS:${PN} = "util-linux-mount util-linux-pivot-root"

do_install() {
    install -d ${D}${base_sbindir}
    install -m 0755 ${UNPACKDIR}/hec-preinit.sh ${D}${base_sbindir}/hec-preinit
    sed -i -e 's|@TMPFS_SIZE@|${HEC_ROOT_TMPFS_SIZE}|' ${D}${base_sbindir}/hec-preinit
}

FILES:${PN} = "${base_sbindir}/hec-preinit"
