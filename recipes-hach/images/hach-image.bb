SUMMARY = "Hach Image with ONLY OSS (Open Source Software)."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software)."

require hach-common.inc

IMAGE_FEATURES:append:r2101-sw = " \
    package-management \
"

IMAGE_POSTPROCESS_COMMAND += "fix_filename"

fix_filename(){
    ln -f -s ${DEPLOY_DIR_IMAGE}/${PN}-${PROJECT}.tar.zst ${DEPLOY_DIR_IMAGE}/${PN}-${MACHINE}.tar.zst
}
