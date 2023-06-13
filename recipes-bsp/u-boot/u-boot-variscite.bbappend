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
"

# BRANCH = "lf_v2022.04_var02"
# COMMIT_SHA = "c075ac258be433eb7db4384298ca21cbea9959e8"
# ENV_DEVICE = "sd"

SRCBRANCH:${MACHINE} = "lf_v2022.04_var02"
SRCREV:${MACHINE} = "c075ac258be433eb7db4384298ca21cbea9959e8"
UBOOT_INITIAL_ENV_DEVICE:${MACHINE} = "sd"

# SRCBRANCH:r2101 = "${BRANCH}"
# SRCREV:r2101 = "${COMMIT_SHA}"
# UBOOT_INITIAL_ENV_DEVICE:r2101 = "${ENV_DEVICE}"
#
# SRCBRANCH:r2102 = "${BRANCH}"
# SRCREV:r2102 = "${COMMIT_SHA}"
# UBOOT_INITIAL_ENV_DEVICE:r2102 = "${ENV_DEVICE}"
#
# SRCBRANCH:r2103 = "${BRANCH}"
# SRCREV:r2103 = "${COMMIT_SHA}"
# UBOOT_INITIAL_ENV_DEVICE:r2103 = "${ENV_DEVICE}"
#
# SRCBRANCH:r9861 = "${BRANCH}"
# SRCREV:r9861 = "${COMMIT_SHA}"
# UBOOT_INITIAL_ENV_DEVICE:r9861 = "${ENV_DEVICE}"

COMPATIBLE_MACHINE = "(mx6-nxp-bsp|mx7-nxp-bsp|mx8-nxp-bsp|mx9-nxp-bsp|r2101|r2102|r2103|r9861)"
