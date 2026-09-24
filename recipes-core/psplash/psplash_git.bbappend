FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append = "\
	file://0001-Removed-background-clearing-to-prevent-white-flicker.patch \
"

SPLASH_IMAGES = "file://psplash-hach.png;outsuffix=default"

# diable psplash on qemu images
SYSTEMD_AUTO_ENABLE:${PN}:qemuall = "disable"
