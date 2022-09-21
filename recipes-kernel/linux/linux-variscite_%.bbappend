FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# Prevent the use of in-tree defconfig
KBUILD_DEFCONFIG:imx8mq-var-dart = ""
unset KBUILD_DEFCONFIG

# Use custom device trees.
CUSTOM_DEVICETREE = "imx8mp-var-som-symphony.dts"

SRC_URI += "\
    file://defconfig \
    file://${CUSTOM_DEVICETREE} \
"

do_configure:append() {
    # For arm64 bit freescale/NXP devices
    cp ${WORKDIR}/${CUSTOM_DEVICETREE} ${S}/arch/arm64/boot/dts/freescale
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi"
