DESCRIPTION = "ONLY OSS tool & packages for Hach's r2101 platform."

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

R2101_PKGS ?= ""
R2101_PKGS:append:r2101 = "openvpn networkmanager-openvpn"

# Add depends lists, if any.
RDEPENDS:${PN} = " ${R2101_PKGS}"

COMPATIBLE_MACHINE = "(r2101)"
