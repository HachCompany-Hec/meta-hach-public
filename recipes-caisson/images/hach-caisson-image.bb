SUMMARY = "Hach Caisson - Base Image"
DESCRIPTION = "Hach Caisson image using Docker with no containers pre-provisioned."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses for
# this image.
LICENSE = "MIT"

inherit core-image features_check

# Add machine learning for i.MX8 SoCs
ML_PKGS ?= ""
#ML_PKGS:mx8-nxp-bsp = "packagegroup-var-ml"

# Add security packages for i.MX8
SEC_PKGS ?= ""
#SEC_PKGS:mx8-nxp-bsp = "packagegroup-var-security"

# Support GPU libs and tools.
USE_GPU_TOOLS ?= ""
USE_GPU_TOOLS:mx8-nxp-bsp = "packagegroup-fsl-tools-gpu"

# Image features.
IMAGE_FEATURES += " \
    splash \
    ssh-server-openssh \
    hwcodecs \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
       bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
                                                       '', d), d)} \
"

CORE_IMAGE_EXTRA_INSTALL += " \
    packagegroup-core-full-cmdline \
    packagegroup-fsl-gstreamer1.0 \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'xterm', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston-init', \
        bb.utils.contains('DISTRO_FEATURES', 'x11', '', '', d), d)} \
"
CORE_IMAGE_EXTRA_INSTALL:append:mx8-nxp-bsp = "\
    ${USE_GPU_TOOLS} \
    ${ML_PKGS} \
    ${SEC_PKGS} \
"

#
# HACH - Docker support.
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

#
# NOTE: Not sure what all packages we need to add, adding some googled suggested packages.
#
TPM_TOOLS_PKGS = " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'tpm2', 'packagegroup-security-tpm2', '', d)} \
"

# Just to avoid building image. This package from tpm2 is causing image to be built. We don't know what we need for TPM
# so, just excluding this for now to avoid error.
TPM_TOOLS_PKGS_REMOVE = " \
    usermount \
"
IMAGE_INSTALL:remove = " ${TPM_TOOLS_PKGS_REMOVE}"

#
# HACH Specific - ALL open source components.
#
# NOTE: Keep libgpiod, so that we can test quick and dirty GPIO pins usign CLI and no container required.
#
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
    tzdata \
    screen \
    tcf-agent \
    openssh-sftp-server \
    \
    libgpiod \
    libgpiod-tools \
    \
    htop \
    stress-ng \
    curl \
    dosfstools \
    i2c-tools \
    nmap \
    \
    ${DOCKER_SUPPORT} \
    ${TPM_TOOLS_PKGS} \
    net-config \
    \
    chromium-ozone-wayland \
"

#
# Add logic to disable CURSOR display on Main display or rather one could call it as disable virtual terminal on Main Display.
#
systemd_disable_vt () {
    rm ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/getty.target.wants/getty@tty*.service
}

IMAGE_PREPROCESS_COMMAND:append = " ${@ 'systemd_disable_vt;' if bb.utils.contains('DISTRO_FEATURES', 'systemd', True, False, d) and bb.utils.contains('USE_VT', '0', True, False, d) else ''} "
