DESCRIPTION = "ONLY OSS tool & packages for Hach's r2102 platform as common package group."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

inherit features_check

# Add security packages
SEC_PKGS = "packagegroup-var-security"
SEC_PKGS:qemuall = ""

# Support GPU libs and tools.
USE_GPU_TOOLS ?= ""

# Support for GStreamer.
USE_GSTREAMER_TOOLS = " \
    packagegroup-fsl-gstreamer1.0 \
    packagegroup-fsl-gstreamer1.0-full \
"
USE_GSTREAMER_TOOLS:qemuall = ""

# Install minimal parts of packagegroup-core-full-cmdline. net-tools for the hostname script blogic.bb needs for its setup script,
# and sysklogd which ensures kernel messages make it to syslog/journald after boot.
USE_OE_CMD_LINE_TOOLS = " \
    net-tools \
    sysklogd \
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
    docker-moby \
    python3-distutils \
    python3-distutils-extra \
    python3-dateutil \
    python3-docutils \
    python3-docker-compose \
"
DOCKER_PKGS ?= ""
DOCKER_PKGS:mx8-nxp-bsp = "${DOCKER_SUPPORT}"
DOCKER_PKGS:mx9-nxp-bsp = "${DOCKER_SUPPORT}"

# Manufacturing packages.
MFG_PKGS ?= ""
MFG_PKGS:append = " \
    python3-gpiod \
    python3-pyserial \
    python3-pyalsaaudio \
    python3-pyaudio \
    python3-spidev \
    python3-pyusb \
"

# Packages that is useful for Hach's software.
R2102_PKGS ?= ""
R2102_PKGS:append = " \
    boost \
    protobuf \
    zeromq \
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
    swupdate-progress \
    swupdate-client \
    umtp \
    libgpiod-tools \
    \
    ${MFG_PKGS} \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " \
    ${SEC_PKGS} \
    ${USE_GPU_TOOLS} \
    ${USE_GSTREAMER_TOOLS} \
    ${USE_OE_CMD_LINE_TOOLS} \
    ${TPM_TOOLS_PKGS} \
    ${DOCKER_PKGS} \
    ${R2102_PKGS} \
"
