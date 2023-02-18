SUMMARY = "Hach Base Image without any proprietary software."
DESCRIPTION = "Hach Base Image without any proprietary software."

require hach-common.inc

# r2101 specific.
R2101_PKGS = "\
    htop \
"
IMAGE_INSTALL:append:r2101 = " ${R2101_PKGS}"

# r2103 specific.
R2103_PKGS = "\
   i2c-tools \
"
IMAGE_INSTALL:append:r2103 = " ${R2103_PKGS}"
