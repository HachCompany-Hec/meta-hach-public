DESCRIPTION = "ONLY OSS tool & packages for Hach's r9861 platform."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

R9861_PKGS ?= ""
R9861_PKGS:append:r9861 = " \
    cifs-utils \
    keyutils \
    samba \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " ${R9861_PKGS}"
