SUMMARY = "Hach SD recovery/install image"

# Set the actual rootfs image recipe for var-recovery.bbclass
VAR_RECOVERY_SD_IMAGE = "recipes-hach/images/hach-image.bb"

# Set the name of the rootfs image
VAR_RECOVERY_TARGET_ROOTFS = "hach-image"

# The target rootfs is installed as a raw squashfs image instead of a tarball
VAR_RECOVERY_TARGET_ROOTFS_TYPES = ".squashfs-zst"

# We need imx-boot so the SD recovery script can install it
VAR_RECOVERY_DEPENDS = "\
   imx-boot \
"

VAR_RECOVERY_IMAGES = "\
    imx-boot \
"
# Give the boot file the name install_yocto.sh expects
VAR_RECOVERY_IMAGE_RENAME[imx-boot] = "imx-boot-sd.bin"

# set the root password to "hach123"
PASSWORD = "\$5\$GkztQHVEBjUem48j\$6no/usSvMi3dMZldtw96gVNJmT2/9cHy/SkMlgHZvZ8"
inherit extrausers
EXTRA_USERS_PARAMS = "\
    usermod -p '${PASSWORD}' root; \
"

# Finally, inherit var-recovery to generate the actual SD image
inherit var-recovery

# Ensure we have the non-busybox version of tar, since install_yocto.sh depends on it.
IMAGE_INSTALL:append = " tar"

# The version string appenended to the image name, just before the .wic.zst extension. By default it's a timestamp,
# instead use the local.conf supplied version and build number so things are more clear.
IMAGE_VERSION_SUFFIX = "-${IMAGE_VERSION}.${IMAGE_BUILD_NUMBER}"

COMPATIBLE_MACHINE = "(mx8mp)"
