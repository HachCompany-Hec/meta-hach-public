SUMMARY = "Hach Image with ONLY OSS (Open Source Software) - debug version."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software) - debug version."

require hach-common.inc

# Add extra Yocto image features useful for debugging
IMAGE_FEATURES += " \
    package-management \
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
    \
    spitools \
    i2c-tools \
    \
    quota \
    \
    kernel-module-sandbox \
    \
    vim \
"
