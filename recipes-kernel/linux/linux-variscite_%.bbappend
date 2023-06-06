FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

LOCALVERSION:r2101 = "-r2101"
LOCALVERSION:r2102 = "-r2102"
LOCALVERSION:r2103 = "-r2103"
LOCALVERSION:r9861 = "-r9861"

# Prevent the use of in-tree defconfig
KBUILD_DEFCONFIG:imx8mp-var-dart = ""
KBUILD_DEFCONFIG:mx8-nxp-bsp = ""
unset KBUILD_DEFCONFIG

BASE_DEVICETREE ?= "r2102.dtsi"

# Use custom device trees.
#
# NOTE: Define custom MACHINE specific dts file, ex. r2101.dts or r2102.dts or r2103.dts or r9861.dts.
#
CUSTOM_DEVICETREE ?= ""
CUSTOM_DEVICETREE:r2101 = "r2101.dts"
CUSTOM_DEVICETREE:r2102 = "r2102.dts"
CUSTOM_DEVICETREE:r2103 = "r2103.dts"
CUSTOM_DEVICETREE:r9861 = "r9861.dts"

SRC_URI += "\
    file://defconfig \
    file://Add_HACH_Machine_Custom_Device_tree.patch \
    file://${CUSTOM_DEVICETREE} \
    file://${BASE_DEVICETREE} \
"

do_configure:append() {
    # For arm64 bit freescale/NXP devices
    cp ${WORKDIR}/${BASE_DEVICETREE}   ${S}/arch/arm64/boot/dts/freescale
    cp ${WORKDIR}/${CUSTOM_DEVICETREE} ${S}/arch/arm64/boot/dts/freescale
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi"

# Add HACH Machines to compatible list.
COMPATIBLE_MACHINE = "(mx8-nxp-bsp|r2101|r2102|r2103|r9861)"
