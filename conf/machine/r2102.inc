MACHINEOVERRIDES =. "mx8mp:"

# Must have all NXP i.MX8x related definitions.
require conf/machine/include/imx-base.inc
require conf/machine/include/arm/armv8a/tune-cortexa53.inc

# Must have all variscite related definitions.
require conf/machine/variscite.inc
require conf/machine/variscite_bcm43xx.inc

# Variscite BSP default providers
PREFERRED_PROVIDER_virtual/kernel:imx8mp-var-dart ?= "linux-variscite"
PREFERRED_PROVIDER_u-boot:imx8mp-var-dart ?= "u-boot-variscite"
PREFERRED_PROVIDER_u-boot-fw-utils:imx8mp-var-dart ?= "u-boot-fw-utils"
PREFERRED_PROVIDER_virtual/bootloader:imx8mp-var-dart ?= "u-boot-variscite"

MACHINE_EXTRA_RRECOMMENDS:remove = " imx-m7-demos"

# Default Variscite BSP definitions.
KERNEL_DEVICETREE = " \
    freescale/imx8mp-var-som-symphony.dtb \
    freescale/imx8mp-var-som-symphony-2nd-ov5640.dtb \
    freescale/imx8mp-var-som-symphony-m7.dtb \
    freescale/imx8mp-var-som-symphony-2nd-ov5640-m7.dtb \
    freescale/imx8mp-var-som-symphony-basler-isp0.dtb \
"

ATF_PLATFORM = "imx8mp"
ATF_LOAD_ADDR = "0x970000"

#
## Set DDR FIRMWARE - Keep SOM specific stuff in common INC file, assuming SOM selection is based on platform and not
##                    per product/machine.
#
DDR_FIRMWARE_NAME = " \
    lpddr4_pmu_train_1d_dmem_202006.bin \
    lpddr4_pmu_train_1d_imem_202006.bin \
    lpddr4_pmu_train_2d_dmem_202006.bin \
    lpddr4_pmu_train_2d_imem_202006.bin \
"

#
## U-Boot - Keep default boot loader from SOM vendor.
#
SPL_BINARY = "spl/u-boot-spl.bin"
UBOOT_CONFIG ??= "sd"
UBOOT_CONFIG[sd] = "imx8mp_var_dart_config,sdcard"
UBOOT_DTB_NAME  = "imx8mp-var-dart-dt8mcustomboard.dtb"
UBOOT_DTB_EXTRA = "imx8mp-var-dart-dt8mcustomboard-legacy.dtb imx8mp-var-som-symphony.dtb"
UBOOT_SUFFIX = "bin"
UBOOT_MAKE_TARGET = "all"

IMAGE_BOOTLOADER = "imx-boot"

PREFERRED_PROVIDER_u-boot:imx8mp-var-dart = "u-boot-variscite"
PREFERRED_PROVIDER_virtual/bootloader:imx8mp-var-dart = "u-boot-variscite"

# Set imx-mkimage boot target
IMXBOOT_TARGETS = "flash_evk"

IMX_BOOT_SOC_TARGET = "iMX8MP"

# Extra firmware package name, that is required to build boot container for fslc bsp
IMX_EXTRA_FIRMWARE = "firmware-imx-8m"

# Default Serial console. Typically this is set in uboot as well kernel device trees and settings. Keep default that
# comes from SOM vendor so that on our custom carrier board, we can use serial console as is without flashing our custom
# u-boot. In most case board will be bricked if proper settings are not made.
SERIAL_CONSOLES = "115200;ttymxc0 115200;ttymxc1"

ROOTFS_SIZE = "3700"
LOADADDR = ""
IMX_BOOT_SEEK = "32"

# NXP Trusted execution environment.
TEE_CFG_DDR_SIZE ?= "0x100000000"

#
## Add machine features.
#
DISTRO_FEATURES:append =  " virtualization tpm"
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

# Accept the license for libft4222, which is a binary from FTDI
LICENSE_FLAGS_ACCEPTED += "ftdi"

# Bitbake command line variables to allow CI to control the build parameters.
FW_BRANCH ?= "develop"
FW_COMMIT ?= "${AUTOREV}"
UI_BRANCH ?= "develop"
UI_COMMIT ?= "${AUTOREV}"
