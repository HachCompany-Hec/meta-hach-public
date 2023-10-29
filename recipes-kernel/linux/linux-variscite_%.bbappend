FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

LOCALVERSION:${MACHINE} = "-${MACHINE}"

# Use "imx8mp-var-dart" specific Kernel branch. Previously it was picking wrong version due to default MACHINE name.
SRCBRANCH:${MACHINE} = "lf-5.15.y_var01"
SRCREV:${MACHINE} = "ea8935a3f0aabb0a774c7ea7c58be529c15f2af0"
LINUX_VERSION:${MACHINE} = "5.15.71"

# Prevent the use of in-tree defconfig
KBUILD_DEFCONFIG:mx8-nxp-bsp = ""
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
    file://${CUSTOM_DEVICETREE} \
    file://${BASE_DEVICETREE} \
    \
    file://${ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE} \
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
COMPATIBLE_MACHINE = "(mx6-nxp-bsp|mx8-nxp-bsp|mx9-nxp-bsp|r2101|r2102|r2103|r9861)"
