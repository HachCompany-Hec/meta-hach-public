# HEC platform distro, based on fsl-imx-xwayland

include conf/distro/fsl-imx-xwayland.conf

MACHINEOVERRIDES =. "hach-common:"

DISTROOVERRIDES:append = ":${DISTRO}"

DISTRO_FEATURES:append = " tpm virtualization"

# Let npds overwrite removed distro features
DISTRO_FEATURES_REMOVE ?= "3g wifi"
DISTRO_FEATURES:remove = " ${DISTRO_FEATURES_REMOVE} "

# Packages added to all images (including core-image-minimal)
IMAGE_INSTALL:append = " modemmanager networkmanager"
IMAGE_INSTALL:remove = " ofono connman connman-gnome connman-client"

# Completely remove timesyncd package, which can prevent chronyd from starting in certain cases. This is a workaround
# solution for HEC-1320. The chronyd recipe attempts to disable the timesyncd service, but fails if another recipe has a
# first-boot script (eg. blogic). Since it fails to disable timesyncd, chronyd doesn't start on first boot.
PACKAGECONFIG:remove:pn-systemd = "timesyncd"

INIT_MANAGER = "systemd"

# Bitbake command line variables to allow CI to control the build parameters.
FW_BRANCH ?= "develop"
FW_COMMIT ?= "${AUTOREV}"

# Use latest libgpiod version 2.0 instead of 1.6.4, which is default set by Variscite.
PREFERRED_VERSION_libgpiod:qemuall = "2.0"
PREFERRED_VERSION_libgpiod:var-som = "2.0"

#
# Default recipe i.e. provided and come from meta-variscite-sdk layer has version "1.21.2" whereas main meta-virtualization
# has version of "1.29.2". Which is latest.
#
# Main issue of using Variscite provided compose recipe adds docker-compose executable, i.e. is failing due to couple of
# python runtime dependency. Let's use latest from meta-virtualization so that this new version works on Kirkstone Yocto.
#
PREFERRED_VERSION_python3-docker-compose ?= "1.29%"

# Disable fallback DNS servers, which can cause performance issues when public internet access is not available and may
# not be desired on a user network.
PACKAGECONFIG:append:pn-systemd = "no-dns-fallback"

# Include special dev-only (no runtime) packages in the SDK
TOOLCHAIN_TARGET_TASK:append = " cppzmq-dev valijson-dev"

# Include build-time dependencies for Hach software in the SDK
TOOLCHAIN_HOST_TASK:append = " nativesdk-protobufjson nativesdk-libgl-mesa"

# Make the logs persistant across reboots. When this is set to "yes" (the default) a tmpfs (ramdisk) is mounted to 
# /var/log.
VOLATILE_LOG_DIR = "no"

# Add static user/group ID files for the specific product distro we are building
USERADD_UID_TABLES:append = " files/${DISTRO}/passwd"
USERADD_GID_TABLES:append = " files/${DISTRO}/group"

# Build extra mesa drivers in the native recipe, so they end up in the SDK. gallium-llvm builds most newer nvidia/radeon drivers,
# but call out r600 and virtual GL too. Without these, running QEMU from the SDK with graphics will fall back to limited software
# rendering.
PACKAGECONFIG:append:pn-nativesdk-mesa = " gallium-llvm r600 virgl"

# Include a /etc/buildinfo file on the rootfs with build info (eg. image name). Additional variables can be added below.
INHERIT += "image-buildinfo"
IMAGE_BUILDINFO_VARS:append = " DATETIME DISTRO_NAME IMAGE_BASENAME MACHINE TUNE_PKGARCH" 
IMAGE_BUILDINFO_VARS:append = " MACHINE_FEATURES DISTRO_FEATURES COMMON_FEATURES IMAGE_FEATURES"
IMAGE_BUILDINFO_VARS:append = " TUNE_FEATURES TARGET_FPU"

