FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

LOCALVERSION:${MACHINE} = "-${MACHINE}"

# Prevent the use of in-tree defconfig
KBUILD_DEFCONFIG:mx8-nxp-bsp = ""
unset KBUILD_DEFCONFIG

LEGACY_BASE_DEVICE_TREE ?= "r2102-legacy.dtsi"
ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE ?= "r2102_rev_1.dtsi"
ADAPTER_BOARD_REV_2_BASE_DEVICE_TREE ?= "r2102_rev_2.dtsi"
HACH_DTS_FILENAME = "hach.dts"

DTS_KERNEL_SRC_LOCATION ?= ""
DTS_KERNEL_SRC_LOCATION:mx8-nxp-bsp = "arch/arm64/boot/dts/freescale"

SRC_URI += "\
    file://defconfig \
    file://Add_HACH_Machine_Custom_Device_tree.patch \
    file://Revert-net-phy-balance-calls-to-suspend-and-resume.patch \
    file://${ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE} \
    file://${ADAPTER_BOARD_REV_2_BASE_DEVICE_TREE} \
    file://${HACH_DTS_FILENAME} \
"

# MACHINE r2103 specific.
SRC_URI:append:r2103 = " \
    file://Reduce-unnecessary-resets-to-ksz-switch.patch \
"

do_configure:append() {
    cp ${WORKDIR}/${ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${ADAPTER_BOARD_REV_2_BASE_DEVICE_TREE} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${HACH_DTS_FILENAME} ${S}/${DTS_KERNEL_SRC_LOCATION}
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi"

# Add HACH Machines to compatible list.
COMPATIBLE_MACHINE = "(mx8-nxp-bsp|mx9-nxp-bsp|r2101|r2102|r2103|r9861)"
