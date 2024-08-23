DESCRIPTION = "Microsoft Azure related components and tools"

PACKAGE_ARCH = "${MACHINE_ARCH}"
inherit packagegroup

AZURE_PKGS ?= ""
AZURE_PKGS:append = " \
    aziotd \
    aziotctl \
    aziot-keys \
    \
    tpm2-pkcs11-tools \
    python3-tpm2-pytss \
    tpm2-openssl \
"

# Add depends lists, if any.
RDEPENDS:${PN} = " ${AZURE_PKGS}"

