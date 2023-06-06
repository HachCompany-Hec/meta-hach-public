SUMMARY = "U-Boot for HACH products based on Variscite's i.MX System-On-Modules."

#
## Search path for U-boot environment file related.
##
## NOTE: Do note here that this is small deviation per Variscite. They explicitely add this recipe Directory path to get
##       "fw_env.config" file in u-boot. Sticking with pattern from Vendor SDK.
#
FILESEXTRAPATHS:prepend := "${THISDIR}/u-boot-fw-utils:"

#
## U-Boot source code patch or Diff files must locate under u-boot-variscite recipe directory. Sticking with pattern as
## per Yocto.
#
FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

#
## Add files realted to patch/diff.
#
SRC_URI += "\
    file://set_kernel_fdt_file_uboot_env_settings.diff \
"

COMPATIBLE_MACHINE = "(mx6-nxp-bsp|mx7-nxp-bsp|mx8-nxp-bsp|r2101|r2102|r2103|r9861)"
