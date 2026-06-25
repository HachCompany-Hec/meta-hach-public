FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

LOCALVERSION:${MACHINE} = "-${PROJECT}"

# Prevent the use of in-tree defconfig
KBUILD_DEFCONFIG:mx8-nxp-bsp = ""
unset KBUILD_DEFCONFIG

BASE_DTSI ?= "hec_rev_A.dtsi"
HACH_DTS_FILENAME = "hach_device.dts"

# TODO: To be obsolete Rev 3 & 4...
REV_3_BASE_DTSI ?= "hec_rev_3.dtsi"
REV_4_BASE_DTSI ?= "hec_rev_4.dtsi"

BOOT_SPLASH_FILENAME ?= "hach_splash800x480.ppm"

DTS_KERNEL_SRC_LOCATION ?= ""
DTS_KERNEL_SRC_LOCATION:mx8-nxp-bsp = "arch/arm64/boot/dts/freescale"

SRC_URI += "\
    file://defconfig \
    \
    file://0001-RND-2193-imx8mp-var-dart-Move-gpu_reserved-below-1GB.patch \
    file://0002-imx8mp_var_dart-Delete-linux-cma-node.patch \
    file://0003-Add_HACH_Machine_Custom_Device_tree.patch \
    file://0004-Reduce-unnecessary-resets-to-ksz-switch.patch \
    file://0005-allow_dsa_cpu_port_mirror.patch \
    file://0006-pca9450-swreset.patch \
    file://0007-rtnetlink-guard-NULL-dev_name-and-bus-name-in-rtnl_fill_ifinfo.patch \
    file://0008-dwc3-allow-userspace-usb-role-control-via-sysfs.patch \
    file://0009-extcon-ptn5150-add-sysfs-role-override-for-testing.patch \
    file://0010-usb-gadget-u_ether-fix-use-after-free-of-gadget-dev-on-role-switch.patch \
    \
    file://${BASE_DTSI} \
    file://${HACH_DTS_FILENAME} \
    file://${BOOT_SPLASH_FILENAME} \
    \
    file://${REV_3_BASE_DTSI} \
    file://${REV_4_BASE_DTSI} \
"

do_configure:append() {
    cp ${WORKDIR}/${BASE_DTSI} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${HACH_DTS_FILENAME} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${BOOT_SPLASH_FILENAME} ${S}/drivers/video/logo/logo_variscite_clut224.ppm

    # TODO: To be obsolete & remove...
    cp ${WORKDIR}/${REV_3_BASE_DTSI} ${S}/${DTS_KERNEL_SRC_LOCATION}
    cp ${WORKDIR}/${REV_4_BASE_DTSI} ${S}/${DTS_KERNEL_SRC_LOCATION}
}

# Add these TPM kernel module to auto load.
KERNEL_MODULE_AUTOLOAD += " tpm tpm_tis_core tpm_tis_spi"
