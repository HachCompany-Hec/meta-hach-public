FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://udev-trigger-prioritize-graphics.conf"

# psplash-start@fb0.service only runs once udev tags dev-fb0.device with SYSTEMD_WANTS (via
# /etc/udev/rules.d/fb.rules), but systemd-udev-trigger's initial coldplug sweep only prioritizes
# the module/block/tpmrm/net/tty/input subsystems (systemd upstream default). The "graphics"
# subsystem (fb0) is left in the back of the unprioritized queue, behind our boat-load of I2C,
# GPIO, SPI, hwmon and thermal devices, each of whose udev rules run their own RUN+= helper
# scripts. On r2103-hw this was observed to delay dev-fb0.device (and hence psplash's actual
# start) by ~2.8s versus when the kernel driver itself registers fb0 (journalctl -k vs dmesg
# comparison during boot), even though psplash's own unit has no unnecessary dependencies and
# starts the instant its device becomes available. Adding "graphics" to --prioritized-subsystem
# makes udev process the framebuffer's add event in the same early batch as block/net/tty/input,
# which is enough to let the splash screen start noticeably earlier without reordering or
# duplicating any of our own device rules.
do_install:append() {
    install -Dm 0644 ${UNPACKDIR}/udev-trigger-prioritize-graphics.conf \
        ${D}${systemd_unitdir}/system/systemd-udev-trigger.service.d/prioritize-graphics.conf
}

FILES:${PN} += "${systemd_unitdir}/system/systemd-udev-trigger.service.d/prioritize-graphics.conf"
