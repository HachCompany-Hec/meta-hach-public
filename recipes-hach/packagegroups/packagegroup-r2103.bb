DESCRIPTION = "ONLY OSS tool & packages for Hach's r2103 platform."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

R2103_PKGS ?= ""
R2103_PKGS:append:r2103 = " \
    i2c-tools \
    packagegroup-azure \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " ${R2103_PKGS}"

COMPATIBLE_MACHINE = "(r2103)"
