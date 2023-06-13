SUMMARY = "Hach Image with ONLY OSS (Open Source Software)."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software)."

require hach-common.inc

# # r2101 specific.
# IMAGE_INSTALL:append:r2101 = " packagegroup-r2101"
#
# # r2102 specific.
# IMAGE_INSTALL:append:r2102 = " packagegroup-r2102"
#
# # r2103 specific.
# IMAGE_INSTALL:append:r2103 = " packagegroup-r2103"
#
# # r9861 specific.
# IMAGE_INSTALL:append:r9861 = " packagegroup-r9861"

IMAGE_INSTALL:append:${MACHINE} = " packagegroup-${MACHINE}"
