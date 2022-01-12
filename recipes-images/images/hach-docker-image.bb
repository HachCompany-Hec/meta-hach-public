SUMMARY = "HACH Docker image"
DESCRIPTION = "HACH Docker image based on Toradex TorizonCor Linux with no containers pre-provisioned."
LICENSE = "MIT"

# Inherit from Toradex torizon core docker image.
require recipes-images/images/torizon-core-docker.bb

# HACH Specific.
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
"
