SUMMARY = "Simple module for sandbox testing"
DESCRIPTION = "${SUMMARY}"
LICENSE = "CLOSED"

inherit module

SRC_URI = " \
    file://Makefile \
    file://sandbox.c \
    file://sandbox.conf \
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
