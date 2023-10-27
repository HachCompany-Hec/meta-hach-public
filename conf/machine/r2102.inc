MACHINEOVERRIDES =. "mx93:"

require conf/machine/include/imx-base.inc
require conf/machine/include/arm/armv8-2a/tune-cortexa55.inc

require conf/machine/variscite.inc

# Lines from imx93-var-som.conf below
# -----------------------------------------------------------------------------

# Variscite BSP default providers
PREFERRED_PROVIDER_virtual/kernel:imx93-var-som ?= "linux-variscite"
PREFERRED_PROVIDER_u-boot:imx93-var-som ?= "u-boot-variscite"
PREFERRED_PROVIDER_u-boot-fw-utils:imx93-var-som ?= "u-boot-fw-utils"
PREFERRED_PROVIDER_virtual/bootloader:imx93-var-som ?= "u-boot-variscite"
PREFERRED_RPROVIDER_ethos-u-firmware ?= "freertos-variscite"

MACHINE_FEATURES += "pci wifi bluetooth iw612"

KERNEL_DEVICETREE = " \
    freescale/imx93-var-som-symphony.dtb \
    freescale/imx93-var-som-symphony-m33.dtb \
    \
    freescale/imx93-var-som-wbe-symphony.dtb \
"
UBOOT_DTB_NAME = "imx93-var-som-symphony.dtb"

LOADADDR = ""
UBOOT_SUFFIX = "bin"
UBOOT_MAKE_TARGET = ""

SPL_BINARY = "spl/u-boot-spl.bin"

UBOOT_CONFIG ??= "sd"
UBOOT_CONFIG[sd]   = "imx93_var_som_defconfig,sdcard"

# Set ATF platform name
ATF_PLATFORM = "imx93"

IMXBOOT_TARGETS_SD   = "flash_singleboot"
IMXBOOT_TARGETS = "${IMXBOOT_TARGETS_SD}"

IMX_BOOT_SOC_TARGET = "iMX9"
IMX_BOOT_SEEK = "32"

# We have to disable SERIAL_CONSOLE due to auto-serial-console
SERIAL_CONSOLES = "115200;ttyLP0"

# Add additional firmware
MACHINE_FIRMWARE:append = " ethos-u-firmware"

DDR_FIRMWARE_NAME = " \
        lpddr4_dmem_1d_v202201.bin \
        lpddr4_dmem_2d_v202201.bin \
        lpddr4_imem_1d_v202201.bin \
        lpddr4_imem_2d_v202201.bin \
"

SECO_FIRMWARE_NAME:mx9-nxp-bsp = "mx93a0-ahab-container.img"

MACHINE_EXTRA_RRECOMMENDS:remove = "imx-m33-demos"

# -----------------------------------------------------------------------------
# End imx93-var-som.conf config lines

#
## Add machine features.
#
DISTRO_FEATURES:append =  " virtualization tpm"
MACHINE_FEATURES:append = " tpm2"

#
## Remove global features that HACH doesn't use.
#
MACHINE_FEATURES:remove = " bluetooth wifi iw612"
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
