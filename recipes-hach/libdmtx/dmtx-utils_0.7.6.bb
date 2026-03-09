SUMMARY = "dmtx-utils"
LICENSE = "LGPL-2.1"
LIC_FILES_CHKSUM = "file://COPYING;md5=4641e94ec96f98fabc56ff9cc48be14b"

DEPENDS += "imagemagick"
DEPENDS += "libdmtx"

inherit autotools pkgconfig

SRC_URI = "git://github.com/dmtx/dmtx-utils.git;branch=master;protocol=https"
SRCREV = "2908291db4dce1d273f0a6a951ac8c074cb2fa6e"
PV = "0.7.6"
S = "${WORKDIR}/git"
