DESCRIPTION = "ONLY OSS tool & packages for Hach's r2101 platform."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

DATAMODEL_PKGS ?= ""
DATAMODEL_PKGS:append:r2101-sw = "\
    python3-pip \
    \
    python3-joblib \
    python3-pandas \
    python3-numpy \
    \
    python3-scipy \
    python3-scikit-learn \
    \
    python3-pyzmq \
    python3-protobuf \
    python3-pybind11 \
    \
    python3-dateutil \
    python3-pytz \
    python3-six \
    \
    python3-xlsxwriter \
"

R2101_PKGS ?= ""
R2101_PKGS:append:r2101-sw = "\
    htop \
    iftop \
    stress-ng \
    quota \
    ldd \
    ltrace \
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
    ${DATAMODEL_PKGS} \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " \
    ${R2101_PKGS} \
"
