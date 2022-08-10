SUMMARY = "Hach Caisson - Base Image"
DESCRIPTION = "Hach Caisson image using Docker with no containers pre-provisioned."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses for
# this image.
LICENSE = "MIT"

inherit core-image features_check

# Add machine learning for i.MX8 SoCs
ML_PKGS ?= ""
#ML_PKGS:mx8 = "packagegroup-var-ml"

#ERPC_COMPS ?= ""
#ERPC_COMPS_append_mx7ulp = "packagegroup-imx-erpc"

# Support GPU libs and tools.
USE_GPU_TOOLS ?= ""
USE_GPU_TOOLS:mx8 = "packagegroup-fsl-tools-gpu \
                     packagegroup-fsl-tools-gpu-external \
"

# Image features.
IMAGE_FEATURES += " \
    splash \
    ssh-server-openssh \
    hwcodecs \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
       bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
                                                       '', d), d)} \
"

# ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland xterm', '', d)}
CORE_IMAGE_EXTRA_INSTALL += " \
    packagegroup-core-full-cmdline \
    ${USE_GPU_TOOLS} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'xterm', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston-init', \
        bb.utils.contains('DISTRO_FEATURES', 'x11', '', '', d), d)} \
    ${ML_PKGS} \
"

#
# HACH - Docker support.
#
REQUIRED_DISTRO_FEATURES += "virtualization"
DOCKER_SUPPORT ?= ""
DOCKER_SUPPORT:mx8 = "docker-ce \
                      python3-docker-compose \
"

#
# HACH Specific - ALL open source components.
#
# NOTE: Keep libgpiod, so that we can test quick and dirty GPIO pins usign CLI and no container required.
#
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
    tzdata \
    \
    libgpiod \
    libgpiod-tools \
    \
    htop \
    stress-ng \
    curl \
    dosfstools \
    i2c-tools \
    \
    iotedge-cli \
    iotedge-daemon \
    \
    ${DOCKER_SUPPORT} \
"

#
# Add logic to disable CURSOR display on Main display or rather one could call it as disable virtual terminal on Main Display.
#
systemd_disable_vt () {
    rm ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/getty.target.wants/getty@tty*.service
}

IMAGE_PREPROCESS_COMMAND:append = " ${@ 'systemd_disable_vt;' if bb.utils.contains('DISTRO_FEATURES', 'systemd', True, False, d) and bb.utils.contains('USE_VT', '0', True, False, d) else ''} "
