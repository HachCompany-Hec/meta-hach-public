# Variscite's resize-last-partition-on-first-boot service. Our r2102.wks.in (shared by r2102 and
# r2103) already fixes both rootfs partitions at --fixed-size, filling the whole eMMC with nothing
# left over (confirmed on r2103-hw: parted reports 0 free space after the last partition), so this
# service has nothing to do. Harmless on our hardware today (parted's resizepart 100% is a no-op
# when already at that size, so it succeeds and self-disables rather than retrying every boot like
# it does on boards whose provisioning leaves no free space but where parted errors instead), but
# it's also a swupdate A/B image, and `systemctl disable` doesn't persist across a slot swap - each
# first boot of the other slot pays this cost again for genuinely no benefit.
SYSTEMD_SERVICE:${PN}:remove = "var-expand-partition.service"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://var-fw-env-autofix-no-disable.conf"

do_install:append() {
    install -Dm 0644 ${UNPACKDIR}/var-fw-env-autofix-no-disable.conf \
        ${D}${systemd_unitdir}/system/var-fw-env-autofix.service.d/no-disable.conf
}

FILES:${PN} += "${systemd_unitdir}/system/var-fw-env-autofix.service.d/no-disable.conf"
