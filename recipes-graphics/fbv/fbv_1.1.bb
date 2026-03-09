SUMMARY = "Frame Buffer Viewer"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-only;md5=801f80980d171dd6425610833a22dbe6"
SRC_URI = "git://github.com/godspeed1989/fbv.git;branch=master;protocol=https"

# v1.1
SRCREV = "57f26fb104ef5a718fc934006408719f929f6811"  
S = "${WORKDIR}/git"

inherit pkgconfig

DEPENDS = "libjpeg-turbo libpng"

do_configure() {
    cd ${S}
    ./configure
}

do_compile() {
    oe_runmake CC="${CC}" CFLAGS="${CFLAGS}" LDFLAGS="${LDFLAGS}"
}

do_install() {
    install -D -m 755 ${S}/fbv ${D}/opt/hach/bin/fbv
}

FILES:${PN} += "/opt/hach/bin/fbv"
