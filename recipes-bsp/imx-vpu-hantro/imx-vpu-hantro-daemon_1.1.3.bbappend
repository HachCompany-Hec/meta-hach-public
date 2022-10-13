FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

#SRC_URI = "${FSL_MIRROR}/${BP}.tar.gz"
#SRC_URI[md5sum] = "657af53a73fa9898ef7725dd26934079"
#SRC_URI[sha256sum] = "75f857ddfc53341c425d6dac0e6eb9b5c0281b90b6f6de3ff1b64962d52399c5"

# NOTE: Many times based ISP to your house or company, these FSL/NXP URLs work and does not... Quite unpredectable. So
#       just use local downloaded GZ file.
SRC_URI = "file://${BP}.tar.gz"
