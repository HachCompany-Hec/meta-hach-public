SUMMARY = "Hach common INC with OSS only."
DESCRIPTION = "Hach Base Image with OSS only."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses for
# this image.
LICENSE = "MIT"

inherit core-image

CORE_IMAGE_EXTRA_INSTALL += " \
    \
    packagegroup-r2102 \
    \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'xterm', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston-init', \
        bb.utils.contains('DISTRO_FEATURES', 'x11', '', '', d), d)} \
"

IMAGE_FEATURES += " \
    package-management \
    splash \
    ssh-server-openssh \
    hwcodecs \
    allow-root-login \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
        bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
            '', d), d)} \
"

IMAGE_INSTALL += " \
    cpufrequtils \
    openssh-sftp-server \
    ca-certificates \
    \
    tzdata \
    \
    libgpiod \
    \
    libusb1 \
    \
    expect \
    gdbserver \
    \
    udev-extraconf \
    \
    sqlite3 \
    \
    mtd-utils \
    \
    curl \
    socat \
    \
    e2fsprogs-mke2fs \
    e2fsprogs-e2fsck \
    \
    u-boot-splash \
    u-boot-variscite \
"
# QEMU does not use u-boot
IMAGE_INSTALL:remove:qemuall = " u-boot-variscite"

# build debugfs archive (not part of rootfs or final image)
IMAGE_GEN_DEBUGFS = "1"
IMAGE_FSTYPES_DEBUGFS = "tar.bz2"

#
# Add logic to disable CURSOR display on Main display or rather one could call it as disable virtual terminal on Main Display.
#
systemd_disable_vt () {
    rm ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/getty.target.wants/getty@tty*.service
}

IMAGE_PREPROCESS_COMMAND:append = " ${@ 'systemd_disable_vt;' if bb.utils.contains('DISTRO_FEATURES', 'systemd', True, False, d) and bb.utils.contains('USE_VT', '0', True, False, d) else ''} "

# Compatible Machines.
#
# MACHINE:
#   HACH            - r2101, r2102, r2103, r9861
#   Variscite       - imx8mp-var-dart
#   NXP/Freescale   - mx8-nxp-bsp, mx9-nxp-bsp
#
COMPATIBLE_MACHINE = "(qemuall|imx8mp-var-dart|mx8-nxp-bsp|mx9-nxp-bsp)"

# install project specific packagegroup
IMAGE_INSTALL:append = " packagegroup-${PROJECT}"
