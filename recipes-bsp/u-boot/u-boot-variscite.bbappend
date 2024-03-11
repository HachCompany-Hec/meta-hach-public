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
    file://remove_pinctrl_node.diff \
    file://set-hach-dtb-file-and-config.diff \
    file://r2102.dts \
    file://r2102_rev_2.dtsi \
    file://r2102-u-boot.dtsi \
"

# Install HACH's generic device trees into the uboot source tree.
do_configure:append() {
    cp ${WORKDIR}/r2102.dts ${S}/arch/arm/dts
    cp ${WORKDIR}/r2102_rev_2.dtsi ${S}/arch/arm/dts
    cp ${WORKDIR}/r2102-u-boot.dtsi ${S}/arch/arm/dts
}

COMPATIBLE_MACHINE = "(mx8-nxp-bsp|mx9-nxp-bsp|r2101|r2102|r2103|r9861)"
