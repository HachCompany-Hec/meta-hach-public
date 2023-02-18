FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# NOTE: Many times based ISP to your house or company, these FSL/NXP URLs work and does not... Quite unpredectable. So
#       just use local downloaded GZ file.
SRC_URI = "file://${BP}.tar.gz"
