FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append = "\
	file://0001-Removed-background-clearing-to-prevent-white-flicker.patch \
	file://0001-psplash-Use-Hach-brand-color-for-progress-bar.patch \
"

SPLASH_IMAGES = "file://psplash-hach.png;outsuffix=default"

# diable psplash on qemu images
SYSTEMD_AUTO_ENABLE:${PN}:qemuall = "disable"

# files/psplash-systemd.service is an unmodified copy of oe-core's version. This works around an
# upstream Variscite bug (meta-variscite-bsp-imx commit f8ea74c, "fix psplash startup on i.MX6UL"):
# its psplash_git.bbappend does an unconditional (not machine-scoped) FILESEXTRAPATHS:prepend that
# leaks its imx6ul-var-dart-only psplash-systemd.service into every machine's file search path. That
# version depends on "psplash-start.service", which doesn't exist on our machine (only the templated
# "psplash-start@fb0.service" instance does), so it silently fails its Requires/Condition checks and
# never runs - meaning boot progress updates are never sent to psplash, and the progress bar never
# moves. Since our layer has a higher BBFILE_PRIORITY than meta-variscite-bsp-imx, keeping our own
# copy here (first in FILESPATH) re-shadows their broken one and restores the correct behavior.

# meta-imx-bsp (commit 7b7f3e0d74, "psplash: Disable progress bar [LF-15619]") deliberately builds
# psplash with --disable-progress-bar whenever "wayland" is in DISTRO_FEATURES, because NXP observed
# the bar sometimes visibly updates after Weston has already cleared the splash screen. We've tested
# this on our hardware/timing and prefer the animated bar, so re-enable it by clearing the machine's
# PACKAGECONFIG_REMOVE (our layer has higher BBFILE_PRIORITY than meta-imx-bsp, so this wins).
PACKAGECONFIG_REMOVE:imx-generic-bsp = ""

# We tried adding a systemd unit that blocks weston.service until psplash has actually quit
# (ordering After= it), mirroring plymouth-quit-wait.service. That deadlocks: psplash-systemd
# only tells psplash to quit once systemd's global Manager.Progress D-Bus property reaches 1.0,
# which requires every job in the boot transaction - including our blocking unit's own job - to
# complete first. Since our unit's job can't complete until psplash quits, and psplash can't
# quit until our unit's job completes, boot hangs forever (see
# meta-hach-r2103/recipes-graphics/wayland/weston-init.bbappend, which instead has weston itself
# tell psplash to quit directly once it's ready, avoiding this cycle entirely).

# The kiosk always ends psplash with SIGKILL (see files/psplash-killed-ok.conf). The drop-in marks that kill as success,
# so psplash-start@fb0.service is not reported as failed on every boot.
SRC_URI:append = " file://psplash-killed-ok.conf"

do_install:append() {
    if [ "${@bb.utils.filter('DISTRO_FEATURES', 'systemd', d)}" ]; then
        install -Dm 0644 ${UNPACKDIR}/psplash-killed-ok.conf \
            ${D}${systemd_system_unitdir}/psplash-start@.service.d/psplash-killed-ok.conf
    fi
}

FILES:${PN}:append = " ${systemd_system_unitdir}/psplash-start@.service.d"
