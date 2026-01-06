SUMMARY = "Removes unneeded files from the hplip recipe and adds fix for hpcups crashing due to long distro name"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += "file://0001-limit-size-of-OS-name-array.patch"

do_install:append() {
    rm -rf ${D}${datadir}/hplip
    rm -f ${D}${bindir}/hp-*
}

RDEPENDS:${PN} = ""
INSANE_SKIP:${PN} += "installed-vs-shipped"
