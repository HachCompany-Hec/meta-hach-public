SUMMARY = "Simple module for sandbox testing"
DESCRIPTION = "${SUMMARY}"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=12f884d2ae1ff87c09e5b7ccc2c4ca7e"

inherit module

SRC_URI = " \
    file://Makefile \
    file://sandbox.c \
    file://COPYING \
"

S = "${UNPACKDIR}"

# Instruct the 'insane' class (which does sanity checking) not to check for stripped binaries in debug builds. This
# kernel module should always be stripped, because that will remove the signature and should prevent it from being
# loaded. This is a kind of "canary" - if this kernel module can be loaded then our security configuration is broken
# (it shouldn't be possible to load arbitrary kernel modules).
INSANE_SKIP:${PN} += "already-stripped"

