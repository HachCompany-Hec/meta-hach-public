FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

LOCALVERSION:${MACHINE} = "-${PROJECT}"

# Prevent the use of in-tree defconfig
KBUILD_DEFCONFIG:mx8-nxp-bsp = ""
unset KBUILD_DEFCONFIG

ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE ?= "hec_rev_1.dtsi"
ADAPTER_BOARD_REV_2_BASE_DEVICE_TREE ?= "hec_rev_2.dtsi"
ADAPTER_BOARD_REV_3_BASE_DEVICE_TREE ?= "hec_rev_3.dtsi"
ADAPTER_BOARD_REV_4_BASE_DEVICE_TREE ?= "hec_rev_4.dtsi"
HACH_DTS_FILENAME = "hach_device.dts"

DTS_KERNEL_SRC_LOCATION ?= ""
DTS_KERNEL_SRC_LOCATION:mx8-nxp-bsp = "arch/arm64/boot/dts/freescale"

SRC_URI += "\
    file://defconfig \
    file://Add_HACH_Machine_Custom_Device_tree.patch \
    file://0001-RND-2193-imx8mp-var-dart-Move-gpu_reserved-below-1GB.patch \
    file://0002-imx8mp_var_dart-Delete-linux-cma-node.patch \
    file://${ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE} \
    file://${ADAPTER_BOARD_REV_2_BASE_DEVICE_TREE} \
    file://${ADAPTER_BOARD_REV_3_BASE_DEVICE_TREE} \
    file://${ADAPTER_BOARD_REV_4_BASE_DEVICE_TREE} \
    file://${HACH_DTS_FILENAME} \
"

# Project r2103 specific.
SRC_URI:append:r2103-hw = " \
    file://Reduce-unnecessary-resets-to-ksz-switch.patch \
"

# Project r9861 specific.
SRC_URI:append:r9861-hw = " \
    file://ZZ_Add_Spectrum_Extra_HW_Device_Tree.patch \
    file://hach_device_mb7.dts \
"

do_configure:append() {
    cp ${WORKDIR}/${ADAPTER_BOARD_REV_1_BASE_DEVICE_TREE} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${ADAPTER_BOARD_REV_2_BASE_DEVICE_TREE} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${ADAPTER_BOARD_REV_3_BASE_DEVICE_TREE} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${ADAPTER_BOARD_REV_4_BASE_DEVICE_TREE} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${HACH_DTS_FILENAME} ${S}/${DTS_KERNEL_SRC_LOCATION}
}

do_configure:append:r9861-hw() {
    cp ${WORKDIR}/hach_device_mb7.dts ${S}/${DTS_KERNEL_SRC_LOCATION}
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi"
