FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SPLASH_IMAGES = "file://psplash-hach.png;outsuffix=default"

# Remove the basic service - it sets the progress to 40%, resulting in it going backwards
# since psplash-systemd.service controls it dynamically already. NXPs psplash append added
# this.
SYSTEMD_SERVICE:${PN}:remove = "psplash-basic.service"

# diable psplash on qemu images
SYSTEMD_AUTO_ENABLE:${PN}:qemuall = "disable"

do_install:append() {
    rm ${D}/${systemd_unitdir}/system/psplash-basic.service
}
