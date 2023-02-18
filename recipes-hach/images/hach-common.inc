SUMMARY = "Hach common INC with OSS only."
DESCRIPTION = "Hach Base Image with OSS only."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses for
# this image.
LICENSE = "MIT"

inherit core-image features_check

# Add machine learning for certain SoCs
ML_PKGS ?= ""
#ML_PKGS:mx8-nxp-bsp = "packagegroup-var-ml"

# Add security packages.
SEC_PKGS ?= ""
#SEC_PKGS = "packagegroup-var-security"

# Support GPU libs and tools.
USE_GPU_TOOLS ?= ""
USE_GPU_TOOLS:append:mx8-nxp-bsp = "\
    packagegroup-fsl-tools-gpu \
    packagegroup-fsl-tools-gpu-external \
"

# TPM Support.
TPM_TOOLS_PKGS = "${@bb.utils.contains('MACHINE_FEATURES', 'tpm2', 'packagegroup-security-tpm2 libtss2-tcti-device', '', d)}"

# Docker support.
#   NOTE: Keep python3 distutism dateutil and docutils. Must required for docker-compose to run on target. It depends on
#         these 3 utils. Python3 >= 3.10 has deprecated default distutils and meta-virtulization does not add these by
#         default. It's bug or miss from mainline meta-virtulization. So add them here to fix runtime issue for compose.
#
REQUIRED_DISTRO_FEATURES += "virtualization"
DOCKER_SUPPORT = "\
    docker-ce \
    python3-distutils \
    python3-distutils-extra \
    python3-dateutil \
    python3-docutils \
    python3-docker-compose \
"
DOCKER_PKGS ?= ""
DOCKER_PKGS:mx8-nxp-bsp = "${DOCKER_SUPPORT}"
DOCKER_PKGS:mx9-nxp-bsp = "${DOCKER_SUPPORT}"

CORE_IMAGE_BASE_INSTALL:append:mx8-nxp-bsp = " \
    kernel-modules \
    kernel-module-imx-gpu-viv \
"

CORE_IMAGE_EXTRA_INSTALL += " \
    packagegroup-core-full-cmdline \
    packagegroup-core-full-cmdline-utils \
    packagegroup-core-full-cmdline-multiuser \
    packagegroup-fsl-gstreamer1.0 \
    packagegroup-fsl-gstreamer1.0-full \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'xterm', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston-init', \
    bb.utils.contains('DISTRO_FEATURES', 'x11', '', '', d), d)} \
    ${USE_GPU_TOOLS} \
    ${ML_PKGS} \
    ${SEC_PKGS} \
    ${TPM_TOOLS_PKGS} \
    ${DOCKER_PKGS} \
"

IMAGE_FEATURES += " \
    splash \
    package-management \
    ssh-server-openssh \
    bash-completion-pkgs \
    hwcodecs \
    debug-tweaks \
    nfs-server \
    tools-debug \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
        bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
            '', d), d)} \
"

IMAGE_INSTALL += " \
    cpufrequtils \
    \
    iperf3 \
    tcpdump \
    tcf-agent \
    openssh-sftp-server \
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
    ldd \
    \
    expect \
    gdbserver \
"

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
#   HACH            - r2101, r2102, r2103
#   Variscite       - imx8mp-var-dart
#   NXP/Freescale   - mx8-nxp-bsp
#
COMPATIBLE_MACHINE = "(r2101|r2102|r2103|imx8mp-var-dart|mx8-nxp-bsp)"
