FILESEXTRAPATHS_prepend := "${THISDIR}/linux-variscite:"

CUSTOM_DEVICETREE = "imx8mp-var-som-symphony.dts"

SRC_URI += "\
    file://${CUSTOM_DEVICETREE} \
    file://my_defconfig \
"

KERNEL_DEFCONFIG_imx8mp-var-dart = "${WORKDIR}/my_defconfig"

do_configure_append() {
    # For arm64 bit freescale/NXP devices
    cp ${WORKDIR}/${CUSTOM_DEVICETREE} ${S}/arch/arm64/boot/dts/freescale
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi tpm_infineon"
