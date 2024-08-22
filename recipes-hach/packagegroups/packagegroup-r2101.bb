DESCRIPTION = "ONLY OSS tool & packages for Hach's r2101 platform."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

R2101_PKGS ?= ""
R2101_PKGS:append:r2101-sw = "\
    htop \
    iftop \
    stress-ng \
    quota \
    ldd \
    \
    iperf3 \
    ethtool \
    \
    libgpiod-tools \
    i2c-tools \
    \
    openvpn \
    networkmanager-openvpn \
    \
    rsync \
    \
    python3-pip \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " \
    ${R2101_PKGS} \
"
