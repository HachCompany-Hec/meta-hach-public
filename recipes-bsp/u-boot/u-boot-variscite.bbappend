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
##
## NOTE (wrynose/v2026.04 upgrade): the old header-macro based U-Boot environment
##       (include/configs/imx8mp_var_dart.h CONFIG_EXTRA_ENV_SETTINGS) was replaced
##       upstream by a plain-text env file (board/variscite/imx8mp_var_dart/imx8mp_var_dart.env),
##       so set_kernel_fdt_file_uboot_env_settings.diff, add_swupdate_test.diff, and
##       add_first_boot_saveenv.diff were rewritten to target that file instead.
##       remove_pinctrl_node.diff still applies (content shrunk to just bootph-pre-ram
##       but the referenced pinctrl_reg_usdhc2_vmmc label remains undefined for HEC's
##       own carrier board, so it must still be deleted).
#

# Inherit deploy to pass the file out to the global deploy directory
inherit deploy

# Add dependency for mkimage tool
DEPENDS += "u-boot-tools-native"

# Enviroment image
ENV_FILE_NAME = "u-boot-env-zero.bin"

SRC_URI += "\
    file://set_kernel_fdt_file_uboot_env_settings.diff \
    file://add_swupdate_test.diff \
    file://remove_pinctrl_node.diff \
    file://set-hach-dtb-file-and-config.diff \
    file://add_first_boot_saveenv.diff \
    file://enable-mmc-reg-command.diff \
    file://squashfs.cfg \
    \
    file://hec.dts \
    file://hec_rev_3.dtsi \
    file://hec_rev_4.dtsi \
    file://hec-u-boot.dtsi \
    \
    file://boot.cmd \
"

# Install HACH's generic device trees into the uboot source tree.
do_configure:append() {
    cp ${UNPACKDIR}/hec.dts ${S}/arch/arm/dts
    cp ${UNPACKDIR}/hec_rev_3.dtsi ${S}/arch/arm/dts
    cp ${UNPACKDIR}/hec_rev_4.dtsi ${S}/arch/arm/dts
    cp ${UNPACKDIR}/hec-u-boot.dtsi ${S}/arch/arm/dts

    # Default to warm reboots: a PMIC cold reset can leave the TPM (which nothing else resets) in failure mode.
    # Done in optargs so it survives hec-pin-machine-id.sh overwriting kernelargs.
    envfile=${S}/board/variscite/imx8mp_var_dart/imx8mp_var_dart.env
    sed -i 's/^optargs=setenv bootargs ${bootargs} ${kernelargs};/optargs=setenv bootargs ${bootargs} reboot=warm ${kernelargs};/' $envfile
    grep -q 'reboot=warm' $envfile || bbfatal "failed to add reboot=warm to optargs"
}

do_compile:append() {
    # Generate the file using dd inside the recipe's working directory
    dd if=/dev/zero of=${B}/${ENV_FILE_NAME} bs=4096 count=4
}

do_mkimage() {
    mkimage -A arm -T script -C none -n 'Boot Script' -d ${UNPACKDIR}/boot.cmd ${WORKDIR}/boot.scr
}

addtask do_mkimage after do_compile before do_install

do_deploy:append() {
    install -d ${DEPLOYDIR}
    install -m 0644 ${B}/${ENV_FILE_NAME} ${DEPLOYDIR}/${ENV_FILE_NAME}
}

do_install:append() {
    install -d ${D}/boot
    install -m 0644 ${WORKDIR}/boot.scr ${D}/boot/boot.scr
}

# Add boot.scr to the list of files to be packaged
FILES:${PN} += " \
    /boot/boot.scr \
"