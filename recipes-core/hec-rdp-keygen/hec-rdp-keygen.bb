DESCRIPTION = "Generates the TLS certificate/key and NLA-NTLM credential database Weston's RDP \
screen-share backend needs (see meta-hach-r2103's weston-init.bbappend), using the winpr-makecert \
and winpr-hash tools already shipped by the freerdp package. Runs as an idempotent first-boot \
oneshot service rather than a build-time step, so a boot that gets cut off partway through is \
simply retried next boot, matching the hec-provisioning pattern."
LICENSE = "CLOSED"

inherit systemd

SRC_URI += " \
    file://hec-rdp-keygen.sh \
    file://hec-rdp-keygen.service \
"

# No tarball to unpack, so the default ${UNPACKDIR}/${BP} is never created.
S = "${UNPACKDIR}"

SYSTEMD_SERVICE:${PN} = "hec-rdp-keygen.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

do_install() {
    install -D -m 0755 ${UNPACKDIR}/hec-rdp-keygen.sh ${D}${bindir}/hec-rdp-keygen.sh
    install -D -m 0644 ${UNPACKDIR}/hec-rdp-keygen.service \
                       ${D}${systemd_system_unitdir}/hec-rdp-keygen.service

    # Mount point for the persistent key store bind-mounted at boot (the rootfs is read-only).
    install -d -m 0700 ${D}${sysconfdir}/freerdp/keys
}

FILES:${PN} += "${bindir}/hec-rdp-keygen.sh ${sysconfdir}/freerdp"

# winpr-makecert/winpr-hash are shipped by the freerdp package (already pulled in transitively by
# weston's own RDEPENDS once its "rdp" PACKAGECONFIG is enabled, but declared explicitly here since
# this recipe's own correctness depends on them directly).
RDEPENDS:${PN} += "freerdp"
