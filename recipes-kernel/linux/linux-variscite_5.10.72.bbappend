FILESEXTRAPATHS_prepend := "${THISDIR}/linux-variscite:"

# Prevent the use of in-tree defconfig
unset KBUILD_DEFCONFIG

CUSTOM_DEVICETREE = "imx8mp-var-som-symphony.dts"

SRC_URI += "\
    file://${CUSTOM_DEVICETREE} \
    file://defconfig \
"

do_configure_append() {
    # For arm64 bit freescale/NXP devices
    cp ${WORKDIR}/${CUSTOM_DEVICETREE} ${S}/arch/arm64/boot/dts/freescale
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi tpm_infineon"
