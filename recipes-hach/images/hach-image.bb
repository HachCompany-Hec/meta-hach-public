SUMMARY = "Hach Image with ONLY OSS (Open Source Software)."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software)."

require hach-common.inc

IMAGE_INSTALL:append:${MACHINE} = " packagegroup-${MACHINE}"
