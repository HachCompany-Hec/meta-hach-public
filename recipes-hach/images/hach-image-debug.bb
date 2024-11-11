SUMMARY = "Hach Image with ONLY OSS (Open Source Software) - debug version."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software) - debug version."

require hach-common.inc

# Add extra Yocto image features useful for debugging
IMAGE_FEATURES += " \
    bash-completion-pkgs \
    tools-debug \
"

# Add extra packages useful for debugging
IMAGE_INSTALL += " \
    packagegroup-core-full-cmdline \
    \
    htop \
    iftop \
    \
    iperf3 \
    tcpdump \
    tcf-agent \
    \
    screen \
    \
    libgpiod-tools \
    \
    rsync \
    strace \
    stress-ng \
    curl \
    dosfstools \
    nmap \
    \
    ldd \
    ltrace \
    \
    spitools \
    i2c-tools \
    memtester \
    \
    quota \
    \
    kernel-module-sandbox \
    \
    vim \
"

IMAGE_INSTALL:append:r9861-sw = " \
    pv \
"

# add extra debugging support to qemu debug images
INHIBIT_PACKAGE_DEBUG_SPLIT:qemuall = "1"
INHIBIT_PACKAGE_STRIP:qemuall = "1"
EXTRA_IMAGE_FEATURES:qemuall:append = " dbg-pkgs src-pkgs"

# build packages with debugging info and appropriate optimizations
DEBUG_BUILD = "1"
