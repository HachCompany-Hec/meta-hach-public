FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:r9861-sw = "\
	file://0001-Removed-background-clearing-to-prevent-white-flicker.patch \
"

SPLASH_IMAGES = "file://psplash-hach.png;outsuffix=default"

# Remove the basic service - it sets the progress to 40%, resulting in it going backwards
# since psplash-systemd.service controls it dynamically already. NXPs psplash append added
# this.
SYSTEMD_SERVICE:${PN}:remove = "psplash-basic.service"

do_install:append() {
    rm ${D}/${systemd_unitdir}/system/psplash-basic.service
}
