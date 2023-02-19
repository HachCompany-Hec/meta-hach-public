SUMMARY = "Hach Image with ONLY OSS (Open Source Software)."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software)."

require hach-common.inc

# r2101 specific.
IMAGE_INSTALL:append:r2101 = " packagegroup-r2101"

# r2103 specific.
IMAGE_INSTALL:append:r2103 = " packagegroup-r2103"
