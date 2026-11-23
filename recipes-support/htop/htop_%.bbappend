FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# htop falls back to /etc/htoprc when the user has none; on the RO root it cannot save its own.
SRC_URI += "file://htoprc"

do_install:append() {
    install -D -m 0644 ${UNPACKDIR}/htoprc ${D}${sysconfdir}/htoprc
}
