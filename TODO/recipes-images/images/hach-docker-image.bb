SUMMARY = "HACH Docker image"
DESCRIPTION = "HACH Docker image based on Toradex's TorizonCore Linux OS with no containers pre-provisioned."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses
# for this image.
LICENSE = "MIT"

# Set this flag to TRUE so that easy installer can be installed automatically on target with out human intervention and
# VNC connection.
#
# https://developer.toradex.com/knowledge-base/toradex-easy-installer-detailed-manual#Auto_Installation
#
# TEZI_AUTO_INSTALL -- Defined here (meta-toradex-bsp-common/classes/image_type_tezi.bbclass)
#                      So set this flag to TRUE in our image recipe so that at the end of do_rootfs function call for
#                      this image, TEZI BBCLASS will append this flag to Torizon Image build after our image is build
#                      completely.
TEZI_AUTO_INSTALL = "true"

# Inherit from Toradex torizon core docker image.
require recipes-images/images/torizon-core-docker.bb

# HACH Specific - ALL open source components.
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
    tzdata \
    libgpiod \
    libgpiod-tools \
    \
    stress-ng \
    iotedge-cli \
    iotedge-daemon \
"
