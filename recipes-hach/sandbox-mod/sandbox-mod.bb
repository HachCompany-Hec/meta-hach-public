SUMMARY = "Simple module for sandbox testing"
DESCRIPTION = "${SUMMARY}"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=12f884d2ae1ff87c09e5b7ccc2c4ca7e"

inherit module

SRC_URI = " \
    file://Makefile \
    file://sandbox.c \
    file://sandbox.conf \
    file://COPYING \
"

S = "${WORKDIR}"

RPROVIDES_${PN} += "sandbox-mod"

do_install:append() {
    install -d ${D}${sysconfdir}/modules-load.d/
    install -m 0644 ${S}/sandbox.conf ${D}${sysconfdir}/modules-load.d/
}

FILES:${PN} += " \
    ${sysconfdir}/modules-load.d/sandbox.conf \
"
