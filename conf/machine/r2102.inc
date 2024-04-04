# Lines from imx8mp-var-dart.conf below
# -----------------------------------------------------------------------------

MACHINEOVERRIDES =. "mx8mp:"

require conf/machine/include/imx-base.inc
require conf/machine/include/arm/armv8a/tune-cortexa53.inc

require conf/machine/variscite.inc

# NOTE: Since our hardware doesn't use wireless i.MX8MP SoM, We don't need to include wireless Variscite's INC file.
#require variscite_bcm43xx.inc

# Variscite BSP default providers
PREFERRED_PROVIDER_virtual/kernel:imx8mp-var-dart ?= "linux-variscite"
PREFERRED_PROVIDER_u-boot:imx8mp-var-dart ?= "u-boot-variscite"
PREFERRED_PROVIDER_u-boot-fw-utils:imx8mp-var-dart ?= "u-boot-fw-utils"
PREFERRED_PROVIDER_virtual/bootloader:imx8mp-var-dart ?= "u-boot-variscite"

MACHINE_FEATURES:remove = "nxpiw612-sdio nxpiw416-sdio"

KERNEL_DEVICETREE = " \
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

PREFERRED_PROVIDER_u-boot:imx8mp-var-dart = "u-boot-variscite"
PREFERRED_PROVIDER_virtual/bootloader:imx8mp-var-dart = "u-boot-variscite"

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
DISTRO_FEATURES:append =  " tpm"
MACHINE_FEATURES:append = " tpm2"

#
## Remove global features that HACH doesn't use.
#
MACHINE_FEATURES:remove = " bluetooth wifi"
MACHINE_EXTRA_RDEPENDS:remove = " packagegroup-tools-bluetooth bluealsa wpa-supplicant wireless-regdb-static"
DISTRO_FEATURES:remove = " 3g"

# Packages added to all images (including core-image-minimal)
IMAGE_INSTALL:append = " modemmanager networkmanager"
IMAGE_INSTALL:remove = " ofono connman connman-gnome connman-client"

#
# Default recipe i.e. provided and come from meta-variscite-sdk layer has version "1.21.2" whereas main meta-virtualization
# has version of "1.29.2". Which is latest.
#
# Main issue of using Variscite provided compose recipe adds docker-compose executable, i.e. is failing due to couple of
# python runtime dependency. Let's use latest from meta-virtualization so that this new version works on Kirkstone Yocto.
#
PREFERRED_VERSION_python3-docker-compose ?= "1.29%"

#
# If any machine disables wireless kernel configurations then due to the NXP's implementation under meta-imx dependency
# it will fail to build recipe. However we do not need these SDK & kernel module since our hardware is non-wireless.
#
MACHINE_EXTRA_RRECOMMENDS:remove = " nxp-wlan-sdk kernel-module-nxp-wlan imx-m7-demos"

# Add Test kernel module for testing the security features and workflow design.
MACHINE_ESSENTIAL_EXTRA_RRECOMMENDS:append = " kernel-module-sandbox"

# Accept the license for libft4222, which is a binary from FTDI
LICENSE_FLAGS_ACCEPTED += "ftdi"

# Bitbake command line variables to allow CI to control the build parameters.
FW_BRANCH ?= "develop"
FW_COMMIT ?= "${AUTOREV}"


# Completely remove timesyncd package, which can prevent chronyd from starting in certain cases. This is a workaround
# solution for HEC-1320. The chronyd recipe attempts to disable the timesyncd service, but fails if another recipe has a
# first-boot script (eg. blogic). Since it fails to disable timesyncd, chronyd doesn't start on first boot.
PACKAGECONFIG:remove:pn-systemd = "timesyncd"

# Disable fallback DNS servers, which can cause performance issues when public internet access is not available and may
# not be desired on a user network.
PACKAGECONFIG:append:pn-systemd = "no-dns-fallback"
