DESCRIPTION = "ONLY OSS tool & packages for Hach's r2102 platform as common package group."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

# Add machine learning for certain SoCs
ML_PKGS ?= ""
ML_PKGS:mx8-nxp-bsp = "packagegroup-var-ml"
ML_PKGS:mx9-nxp-bsp = "packagegroup-var-ml"

# Add security packages
SEC_PKGS = "packagegroup-var-security"

# Support GPU libs and tools.
USE_GPU_TOOLS ?= ""
USE_GPU_TOOLS:append:mx8-nxp-bsp = "\
    packagegroup-fsl-tools-gpu \
    packagegroup-fsl-tools-gpu-external \
"

# Support for GStreamer.
USE_GSTREAMER_TOOLS ?= ""
USE_GSTREAMER_TOOLS:append = " \
    packagegroup-fsl-gstreamer1.0 \
    packagegroup-fsl-gstreamer1.0-full \
"

# User OE command line package group.
USE_OE_CMD_LINE_TOOLS = " \
    packagegroup-core-full-cmdline \
    packagegroup-core-full-cmdline-utils \
    packagegroup-core-full-cmdline-multiuser \
"

# TPM Support.
TPM_TOOLS_PKGS = "${@bb.utils.contains('MACHINE_FEATURES', 'tpm2', 'packagegroup-security-tpm2 libtss2-tcti-device', '', d)}"

# Docker support.
#   NOTE: Keep python3 distutism dateutil and docutils. Must required for docker-compose to run on target. It depends on
#         these 3 utils. Python3 >= 3.10 has deprecated default distutils and meta-virtualization does not add these by
#         default. It's bug or miss from mainline meta-virtualization. So add them here to fix runtime issue for compose.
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

# Packages that is useful for Hach's software.
R2102_PKGS ?= ""
R2102_PKGS:append = " \
    boost \
    protobuf \
    zeromq \
    cppzmq-dev \
    jsoncpp \
    libavahi-client \
    avahi-utils \
    libevent \
    systemd-analyze \
    \
    chrony \
    mosquitto \
    nginx \
    swupdate-lua \
    \
    packagegroup-azure \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " \
    ${ML_PKGS} \
    ${SEC_PKGS} \
    ${USE_GPU_TOOLS} \
    ${USE_GSTREAMER_TOOLS} \
    ${USE_OE_CMD_LINE_TOOLS} \
    ${TPM_TOOLS_PKGS} \
    ${DOCKER_PKGS} \
    ${R2102_PKGS} \
"

# Compatible Machines.
#
# MACHINE:
#   HACH            - r2101, r2102, r2103, r9861
#   Variscite       - imx8mp-var-dart
#   NXP/Freescale   - mx8-nxp-bsp
#
COMPATIBLE_MACHINE = "(r2101|r2102|r2103|r9861|imx8mp-var-dart|mx8-nxp-bsp)"
