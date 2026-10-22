# meta-variscite-hab replaces the deployed imx-boot with the signed image, but uuu_bootloader_tag has already created
# imx-boot.tagged (used by our wic) from the unsigned one. Regenerate it so the wic contains the signed bootloader.
do_deploy:append:hab() {
    if [ -e "${S}/signed-${BOOT_IMAGE_SD}" ]; then
        cp ${DEPLOYDIR}/${UUU_BOOTLOADER} ${DEPLOYDIR}/${UUU_BOOTLOADER}.tagged
        stat -L -cUUUBURNXXOEUZX7+A-XY5601QQWWZ%sEND ${DEPLOYDIR}/${UUU_BOOTLOADER}.tagged \
            >> ${DEPLOYDIR}/${UUU_BOOTLOADER}.tagged
    fi
}
