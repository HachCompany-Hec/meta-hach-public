DESCRIPTION = "ONLY OSS tool & packages for Hach's r9861 platform."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

R9861_PKGS = " \
    opencv \
    cryptsetup \
    cifs-utils \
    keyutils \
    rtl8821au \
    \
    alsa-utils \
    \
    imagemagick \
    libdmtx \    
    dmtx-utils \
    v4l-utils \
    \
    mosquitto-clients \
"

#R9861_PKGS:append:r9861-sw = ""

# Add depends lists, if any.
RDEPENDS:${PN} = " ${R9861_PKGS}"
