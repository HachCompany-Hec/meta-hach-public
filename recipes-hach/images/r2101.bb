SUMMARY = "UV Sensor image based on HACH base image without any proprietary software."
DESCRIPTION = "UV Sensor image with NO proprietary software. "

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses for
# this image.
LICENSE = "MIT"

require recipes-hach/images/hach-base-image.bb

# Add specific packages.
IMAGE_FEATURES += ""
IMAGE_INSTALL += "chromium-ozone-wayland"
