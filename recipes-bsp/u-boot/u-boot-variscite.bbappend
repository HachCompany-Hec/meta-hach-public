SUMMARY = "U-Boot for HACH products based on Variscite's i.MX System-On-Modules."

#
## Search path for U-boot environment file related.
##
## NOTE: Do note here that this is small deviation per Variscite. They explicitly add this recipe Directory path to get
##       "fw_env.config" file in u-boot. Sticking with pattern from Vendor SDK.
#
FILESEXTRAPATHS:prepend := "${THISDIR}/u-boot-fw-utils/hach-common:"

#
## U-Boot source code patch or Diff files must locate under u-boot-variscite recipe directory. Sticking with pattern as
## per Yocto.
#
FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

#
## Add files related to patch/diff.
#
SRC_URI += "\
    file://set_kernel_fdt_file_uboot_env_settings.diff \
    file://add_swupdate_test.diff \
    file://make_type_c_optional.diff \
    file://remove_pinctrl_node.diff \
"

# it would be nice to use variables like ${MACHINE} for these paths, but that breaks SRCPV. Hence, a per machine SRC_URI
# append here. These SRC_URI appends pull in config fragments and device tree files for each machine.
SRC_URI:append:r2102 = "\
    file://r2102.cfg \
    file://r2102.dts \
    file://r2102_rev_1.dtsi \
    file://r2102-u-boot.dtsi \
"

BASE_DEVICETREE ?= "r2102_rev_1.dtsi"

# These branch/rev strings come from meta-variscite-bsp-imx/recipes-bsp/u-boot/u-boot-common.inc.
# The patches above target this particular u-boot version.
SRCBRANCH = "lf_v2023.04_var01"
SRCREV = "23a12fd49fcfe36007e5933fbe39aeabb14fb410"
UBOOT_INITIAL_ENV_DEVICE:${MACHINE} = "sd"

# Install our device trees into the uboot source, for machines that have custom trees
do_configure:append() {
    if [ "${MACHINE}" = "r2102" ]; then
        cp ${WORKDIR}/${MACHINE}.dts ${S}/arch/arm/dts
        cp ${WORKDIR}/${BASE_DEVICETREE} ${S}/arch/arm/dts
        cp ${WORKDIR}/${MACHINE}-u-boot.dtsi ${S}/arch/arm/dts
    fi
}

COMPATIBLE_MACHINE = "(mx8-nxp-bsp|mx9-nxp-bsp|r2101|r2102|r2103|r9861)"
