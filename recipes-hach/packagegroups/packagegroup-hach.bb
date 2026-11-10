DESCRIPTION = "ONLY OSS tool & packages for Hach's platform as common package group."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

inherit features_check

# Support GPU libs and tools.
USE_GPU_TOOLS ?= ""

# Support for GStreamer.
USE_GSTREAMER_TOOLS = " \
    packagegroup-fsl-gstreamer1.0 \
    packagegroup-fsl-gstreamer1.0-full \
"
USE_GSTREAMER_TOOLS:qemuall = ""

# Install minimal parts of packagegroup-core-full-cmdline. net-tools for the hostname script blogic.bb needs for its
# setup script. Also gdb for
# examining core dumps.
USE_OE_CMD_LINE_TOOLS = " \
    net-tools \
    grep \
    sed \
    coreutils \
    gdb \
    \
    procps \
    sysklogd \
"

# TPM Support.
TPM_TOOLS_PKGS = "\
    ${@bb.utils.contains('MACHINE_FEATURES', 'tpm2', 'packagegroup-security-tpm2 libtss2-tcti-device', '', d)} \
"

REQUIRED_DISTRO_FEATURES += "virtualization"
DOCKER_SUPPORT = "\
    docker-moby \
    docker-compose \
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

# Must have packages for HACH's platform solution towards business logic development.
HACH_PKGS = " \
    sqlite3 \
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
    libgpiod \
    libgpiod-tools \
    libusb1 \
    noto-sans-hinted-regular \
    noto-sans-hinted-bold \
    noto-sans-thai-regular \
    noto-sans-thai-bold \
    noto-sans-symbols-regular \
    noto-sans-symbols-bold \
    noto-sans-sc-regular \
    noto-sans-sc-bold \
    noto-sans-tc-regular \
    noto-sans-tc-bold \
    noto-sans-jp-regular \
    noto-sans-jp-bold \
    noto-sans-kr-regular \
    noto-sans-kr-bold \
    \
    ${MFG_PKGS} \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " \
    ${USE_GPU_TOOLS} \
    ${USE_GSTREAMER_TOOLS} \
    ${USE_OE_CMD_LINE_TOOLS} \
    ${TPM_TOOLS_PKGS} \
    ${DOCKER_PKGS} \
    ${HACH_PKGS} \
"
