SUMMARY = "HACH Docker image"
DESCRIPTION = "HACH Docker image based on Toradex's TorizonCore Linux OS with no containers pre-provisioned."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses
# for this image.
LICENSE = "MIT"

# Inherit from Toradex torizon core docker image.
require recipes-images/images/torizon-core-docker.bb

# HACH Specific - ALL open source components.
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
    tzdata \
    libgpiod \
    libgpiod-tools \
"
