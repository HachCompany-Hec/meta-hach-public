# Lines from imx8mp-var-dart.conf below
# -----------------------------------------------------------------------------

require conf/machine/include/imx-base.inc
require conf/machine/include/arm/armv8a/tune-cortexa53.inc

require conf/machine/include/variscite.inc

# NOTE: Since our hardware doesn't use wireless i.MX8MP SoM, We don't need to include wireless Variscite's INC file.
#require variscite_bcm43xx.inc

MACHINEOVERRIDES =. "mx8mp:imx8mp-var-dart:hach-common:"

IMAGE_MACHINE_SUFFIX = "-${PROJECT}"

# Variscite BSP default providers
PREFERRED_PROVIDER_virtual/kernel:${MACHINE} ?= "linux-variscite"
PREFERRED_PROVIDER_u-boot:${MACHINE} ?= "u-boot-variscite"
PREFERRED_PROVIDER_u-boot-fw-utils:${MACHINE} ?= "u-boot-fw-utils"
PREFERRED_PROVIDER_virtual/bootloader:${MACHINE} ?= "u-boot-variscite"

# remove unused wireless firmware brought in by the NXP BSP
MACHINE_FEATURES:remove = " \
    nxp8801-sdio \
    nxp8987-sdio \
    nxp8997-pcie \
    nxp8997-sdio \
    nxp9098-pcie \
    nxp9098-sdio \
    nxpiw612-sdio \
    nxpiw416-sdio \
"

MACHINE_FIRMWARE:remove = "linux-firmware-ath10k"

# remove unused sound related firmware brought in by the NXP BSP
MACHINE_FIRMWARE:remove = "sof-imx sof-zephyr zephyr-demo-imx"

KERNEL_DEVICETREE ?= " \
    freescale/imx8mp-var-dart-dt8mcustomboard.dtb \
    freescale/imx8mp-var-dart-dt8mcustomboard-legacy.dtb \
    freescale/imx8mp-var-dart-dt8mcustomboard-m7.dtb \
    freescale/imx8mp-var-dart-dt8mcustomboard-legacy-m7.dtb \
    freescale/imx8mp-var-dart-dt8mcustomboard-basler-isp0.dtb \
    freescale/imx8mp-var-dart-dt8mcustomboard-legacy-basler-isp0.dtb \
    freescale/imx8mp-var-som-symphony.dtb \
    freescale/imx8mp-var-som-symphony-2nd-ov5640.dtb \
    freescale/imx8mp-var-som-symphony-m7.dtb \
    freescale/imx8mp-var-som-symphony-2nd-ov5640-m7.dtb \
    freescale/imx8mp-var-som-symphony-basler-isp0.dtb \
"

MACHINE_EXTRA_RRECOMMENDS:remove = " imx-m7-demos"

UBOOT_CONFIG ??= "sd"
UBOOT_CONFIG[sd] = "imx8mp_var_dart_config,sdcard"
SPL_BINARY = "spl/u-boot-spl.bin"

ATF_PLATFORM = "imx8mp"
ATF_LOAD_ADDR = "0x970000"

# Set DDR FIRMWARE
DDR_FIRMWARE_NAME = " \
    lpddr4_pmu_train_1d_dmem_202006.bin \
    lpddr4_pmu_train_1d_imem_202006.bin \
    lpddr4_pmu_train_2d_dmem_202006.bin \
    lpddr4_pmu_train_2d_imem_202006.bin \
"

# Set U-Boot DTB
UBOOT_DTB_NAME  = "imx8mp-var-dart-dt8mcustomboard.dtb"
UBOOT_DTB_EXTRA = "imx8mp-var-dart-dt8mcustomboard-legacy.dtb imx8mp-var-som-symphony.dtb"

# Set imx-mkimage boot target
IMXBOOT_TARGETS = "flash_evk"

IMX_BOOT_SOC_TARGET = "iMX8MP"

# Extra firmware package name, that is required to build boot container for fslc bsp
IMX_EXTRA_FIRMWARE = "firmware-imx-8m"

SERIAL_CONSOLES = "115200;ttymxc1"

IMAGE_BOOTLOADER = "imx-boot"

ROOTFS_SIZE = "3700"
LOADADDR = ""
UBOOT_SUFFIX = "bin"
UBOOT_MAKE_TARGET = "all"
IMX_BOOT_SEEK = "32"

PREFERRED_PROVIDER_u-boot:${MACHINE} ?= "u-boot-variscite"
PREFERRED_PROVIDER_virtual/bootloader:${MACHINE} ?= "u-boot-variscite"

TEE_CFG_DDR_SIZE ?= "0x100000000"

# -----------------------------------------------------------------------------
# End imx8mp-var-dart.conf config lines

#
# Generic Linux Kernel DTS Name for all MACHINEs, Do Note that each MACHINE needs to have their hardware specific DTS
# file in to respective MACHINE directory under kernel recipe override so that during runtime appropriate DTS will be
# compiled and installed. ONLY Name is generic but not the content.
#
KERNEL_DEVICETREE = " \
    freescale/hach_device.dtb \
"

#
# Set U-Boot DTB as HACH generic bootloader. This is one genric bootloader for all HACH Machines.
#
UBOOT_DTB_NAME  = "hec.dtb"
UBOOT_DTB_EXTRA = ""

# Set WKS file to configure image partitioning
WKS_FILE:mx8-nxp-bsp = "r2102.wks.in"

# Add wic bitmap, for more efficient flashing. This file maps which blocks are actually used in the .wic image.
IMAGE_FSTYPES += " wic.bmap"

#
## Add machine features.
#
MACHINE_FEATURES:append = " tpm2"

#
## Remove global features that HACH doesn't use.
#
MACHINE_FEATURES:remove = " bluetooth wifi"
MACHINE_EXTRA_RDEPENDS:remove = " \
    packagegroup-tools-bluetooth \
    bluealsa wpa-supplicant \
    wireless-regdb-static \
    iw \
    hdparm \
    hostapd \
"

#
# If any machine disables wireless kernel configurations then due to the NXP's implementation under meta-imx dependency
# it will fail to build recipe. However we do not need these SDK & kernel module since our hardware is non-wireless.
#
MACHINE_EXTRA_RRECOMMENDS:remove = " \
    nxp-wlan-sdk \
    kernel-module-nxp-wlan \
    imx-m7-demos \
"

# Add Test kernel module for testing the security features and workflow design.
MACHINE_ESSENTIAL_EXTRA_RRECOMMENDS:append = " kernel-module-sandbox"

# set default SDK path
SDKPATH = "/opt/hachdev/sdk/hec/${PROJECT}/target"
