FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

LOCALVERSION:${MACHINE} = "-${MACHINE}"

# Prevent the use of in-tree defconfig
KBUILD_DEFCONFIG:mx9-nxp-bsp = ""
unset KBUILD_DEFCONFIG

BASE_DEVICETREE ?= "r2102.dtsi"

# REV-1 Adapter Board File
ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE ?= "r2102_rev_1.dtsi"

# Use custom device trees.
#
# NOTE: Define custom MACHINE specific dts file, ex. r2101.dts or r2102.dts or r2103.dts or r9861.dts.
#
CUSTOM_DEVICETREE ?= ""
CUSTOM_DEVICETREE:${MACHINE} = "${MACHINE}.dts"

SRC_URI += "\
    file://defconfig \
    file://Add_HACH_Machine_Custom_Device_tree.patch \
"

# Using variables in SRC_URI - like BASE_DEVICETREE - will break SRCPV which is used in the parent recipe.
# Hence the machine specific SRC_URIs below.
SRC_URI:append:r2101 = "\
    file://r2102_rev_1.dtsi \
    file://r2101.dts \
"

SRC_URI:append:r2102 = "\
    file://r2102_rev_1.dtsi \
    file://r2102.dts \
"

SRC_URI:append:r2103 = "\
    file://r2102_rev_1.dtsi \
    file://r2103.dts \
"

SRC_URI:append:r9861 = "\
    file://r2102_rev_1.dtsi \
    file://r9861.dts \
"

do_configure:append() {
    # For arm64 bit freescale/NXP devices
    cp ${WORKDIR}/${BASE_DEVICETREE}   ${S}/arch/arm64/boot/dts/freescale
    cp ${WORKDIR}/${CUSTOM_DEVICETREE} ${S}/arch/arm64/boot/dts/freescale

    # Adapter Board base device tree file.
    cp ${WORKDIR}/${ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE} ${S}/arch/arm64/boot/dts/freescale
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi"

# Add HACH Machines to compatible list.
COMPATIBLE_MACHINE = "(mx8-nxp-bsp|mx9-nxp-bsp|r2101|r2102|r2103|r9861)"
