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
    splash \
    package-management \
    ssh-server-openssh \
    bash-completion-pkgs \
    hwcodecs \
    allow-root-login \
    nfs-server \
    tools-debug \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
        bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
            '', d), d)} \
"

IMAGE_INSTALL += " \
    cpufrequtils \
    \
    htop \
    iftop \
    \
    iperf3 \
    tcpdump \
    tcf-agent \
    openssh-sftp-server \
    ca-certificates \
    \
    tzdata \
    screen \
    \
    libgpiod \
    libgpiod-tools \
    \
    libusb1 \
    \
    rsync \
    strace \
    stress-ng \
    curl \
    dosfstools \
    nmap \
    \
    ldd \
    expect \
    gdbserver \
    \
    udev-extraconf \
    \
    spitools \
    i2c-tools \
    \
    sqlite3 \
    \
    mtd-utils \
    quota \
    \
    kernel-module-sandbox \
    \
    openvpn \
    networkmanager-openvpn \
    \
    vim \
"

# include debugging symbols in rootfs for qemu builds
IMAGE_GEN_DEBUGFS:qemuall = "1"
EXTRA_IMAGE_FEATURES:qemuall += "dbg-pkgs" 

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
