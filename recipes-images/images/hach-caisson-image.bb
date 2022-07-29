# Copyright (C) 2015 Freescale Semiconductor
# Released under the MIT license (see COPYING.MIT for the terms)

DESCRIPTION = "NXP Image to validate i.MX machines. \
This image contains everything used to test i.MX machines including GUI, \
demos and lots of applications. This creates a very large image, not \
suitable for production."
LICENSE = "MIT"

inherit core-image features_check

REQUIRED_DISTRO_FEATURES += "virtualization"

### WARNING: This image is NOT suitable for production use and is intended
###          to provide a way for users to reproduce the image used during
###          the validation process of i.MX BSP releases.

# Add machine learning for certain SoCs
ML_PKGS                   ?= ""
ML_PKGS:mx8                = "packagegroup-var-ml"

IMAGE_FEATURES += " \
    splash \
    ssh-server-openssh \
    hwcodecs \
    debug-tweaks \
    tools-debug \
    tools-testapps \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
       bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
                                                       '', d), d)} \
"
ERPC_COMPS ?= ""
ERPC_COMPS_append_mx7ulp = "packagegroup-imx-erpc"

HANTRO_PKGS = ""
HANTRO_PKGS_mx8mm = "imx-vpu-hantro-daemon"
HANTRO_PKGS_mx8mp = "imx-vpu-hantro-daemon"
HANTRO_PKGS_mx8mq = "imx-vpu-hantro-daemon"

CORE_IMAGE_EXTRA_INSTALL += " \
	packagegroup-core-full-cmdline \
	packagegroup-tools-bluetooth \
	packagegroup-imx-tools-audio \
	packagegroup-fsl-tools-gpu-external \
	packagegroup-fsl-tools-testapps \
	packagegroup-fsl-tools-benchmark \
	packagegroup-fsl-gstreamer1.0 \
	packagegroup-fsl-gstreamer1.0-full \
	packagegroup-imx-isp \
	${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'xterm', '', d)} \
	${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland', '', d)} \
	${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston-init', \
	   bb.utils.contains('DISTRO_FEATURES',     'x11', 'packagegroup-core-x11-sato-games', \
							 '', d), d)} \
	nodejs \
	screen \
	tcf-agent \
	openssh-sftp-server \
	libgpiod \
	libgpiod-tools \
	${ML_PKGS} \
"

# HACH Specific - ALL open source components.
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
    tzdata \
    libgpiod \
    libgpiod-tools \
    \
    stress-ng \
    iotedge-cli \
    iotedge-daemon \
"

# only for Android enabled machines
IMAGE_INSTALL:append:imxgpu3d = " \
	android-tools \
	android-tools-adbd \
	android-tools-fstools \
"

# only for DRM enabled machines
IMAGE_INSTALL:append:imxdrm = " \
	libdrm-tests \
"

CORE_IMAGE_EXTRA_INSTALL:append:mx8 = "\
    packagegroup-fsl-tools-gpu \
"

systemd_disable_vt () {
    rm ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/getty.target.wants/getty@tty*.service
}

IMAGE_PREPROCESS_COMMAND:append = " ${@ 'systemd_disable_vt;' if bb.utils.contains('DISTRO_FEATURES', 'systemd', True, False, d) and bb.utils.contains('USE_VT', '0', True, False, d) else ''} "
