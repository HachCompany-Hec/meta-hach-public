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
"

SRCBRANCH:${MACHINE} = "lf_v2022.04_var02"
SRCREV:${MACHINE} = "e79288da3ae864dd6a05e7ed84f6f600f1d8cd97"
UBOOT_INITIAL_ENV_DEVICE:${MACHINE} = "sd"

COMPATIBLE_MACHINE = "(mx6-nxp-bsp|mx7-nxp-bsp|mx8-nxp-bsp|mx9-nxp-bsp|r2101|r2102|r2103|r9861)"
