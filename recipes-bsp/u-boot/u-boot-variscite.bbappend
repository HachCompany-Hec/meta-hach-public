SUMMARY = "U-Boot for HACH products based on Variscite's i.MX System-On-Modules."

#
## Search path for U-boot environment file related.
##
## NOTE: Do note here that this is small deviation per Variscite. They explicitly add this recipe Directory path to get
##       "fw_env.config" file in u-boot. Sticking with pattern from Vendor SDK.
#
FILESEXTRAPATHS:prepend := "${THISDIR}/u-boot-fw-utils:"

#
## U-Boot source code patch or Diff files must locate under u-boot-variscite recipe directory. Sticking with pattern as
## per Yocto.
#
FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

#
## Add files related to patch/diff.
## NOTE: All of the "000[1:5]-ABC.patch" files are defined at Variscite/NXP level base U-Boot recipe. They've not applied
##       these patches in their base U-Boot recipe. So, we're adding them here for our need.
#

# Add dependency for mkimage tool
DEPENDS += "u-boot-tools-native"

SRC_URI += "\
    file://0001-Add-i.MX8MP-LVDS-support-in-uboot.patch \
    file://0002-imx8mp_var_dart-Add-support-for-LVDS.patch \
    file://0003-video-imx8mp_lvds-Add-support-for-LVDS-Channel-1.patch \
    file://0004-Partially-Revert-Add-i.MX8MP-LVDS-support-in-uboot.patch \
    file://0005-imx8mp_lvds-Add-DM_FLAG_IGNORE_DEFAULT_CLKS-flag.patch \
    \
    file://set_kernel_fdt_file_uboot_env_settings.diff \
    file://add_swupdate_test.diff \
    file://remove_pinctrl_node.diff \
    file://set-hach-dtb-file-and-config.diff \
    file://add_first_boot_saveenv.diff \
    \
    file://hec.dts \
    file://hec_rev_3.dtsi \
    file://hec_rev_4.dtsi \
    file://hec-u-boot.dtsi \
    file://fix_splash_emmc_part.diff \
    \
    file://boot.cmd \
"

# Install HACH's generic device trees into the uboot source tree.
do_configure:append() {
    cp ${WORKDIR}/hec.dts ${S}/arch/arm/dts
    cp ${WORKDIR}/hec_rev_3.dtsi ${S}/arch/arm/dts
    cp ${WORKDIR}/hec_rev_4.dtsi ${S}/arch/arm/dts
    cp ${WORKDIR}/hec-u-boot.dtsi ${S}/arch/arm/dts
}

do_mkimage() {
    mkimage -A arm -T script -C none -n 'Boot Script' -d ${WORKDIR}/boot.cmd ${WORKDIR}/boot.scr
}

addtask do_mkimage after do_compile before do_install

do_install:append() {
    install -d ${D}/boot
    install -m 0644 ${WORKDIR}/boot.scr ${D}/boot/boot.scr
}

# Add boot.scr to the list of files to be packaged
FILES:${PN} += " \
    /boot/boot.scr \
"