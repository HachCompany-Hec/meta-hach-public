SUMMARY = "Hach Caisson - Base Image"
DESCRIPTION = "Hach Caisson image using Docker with no containers pre-provisioned."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses for
# this image.
LICENSE = "MIT"

inherit core-image features_check

# Add machine learning for i.MX8 SoCs
ML_PKGS ?= ""
#ML_PKGS:mx8 = "packagegroup-var-ml"

# Support GPU libs and tools.
USE_GPU_TOOLS ?= ""
USE_GPU_TOOLS:mx8 = "packagegroup-fsl-tools-gpu"

# Image features.
IMAGE_FEATURES += " \
    splash \
    ssh-server-openssh \
    hwcodecs \
    post-install-logging \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
       bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
                                                       '', d), d)} \
"

CORE_IMAGE_EXTRA_INSTALL += " \
    packagegroup-core-full-cmdline \
    ${USE_GPU_TOOLS} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'xterm', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland xterm', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston-init', \
        bb.utils.contains('DISTRO_FEATURES', 'x11', '', '', d), d)} \
    ${ML_PKGS} \
"

#
# HACH - Docker support.
#
REQUIRED_DISTRO_FEATURES += "virtualization"
DOCKER_SUPPORT ?= ""
DOCKER_SUPPORT:mx8 = "docker-ce \
                      python3-docker-compose \
"

#
# NOTE: Not sure what all packages we need to add, adding some googled suggested packages.
#
TPM_TOOLS_PKGS = " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'tpm2', 'packagegroup-security-tpm2', '', d)} \
"

# Just to avoid building image. This package from tpm2 is causing image to be built. We don't know what we need for TPM
# so, just excluding this for now to avoid error.
TPM_TOOLS_PKGS_REMOVE = " \
    usermount \
"

#
# HACH Specific - ALL open source components.
#
# NOTE: Keep libgpiod, so that we can test quick and dirty GPIO pins usign CLI and no container required.
#
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
    tzdata \
    \
    libgpiod \
    libgpiod-tools \
    \
    htop \
    stress-ng \
    curl \
    dosfstools \
    i2c-tools \
    \
    ${DOCKER_SUPPORT} \
    \
    ${TPM_TOOLS_PKGS} \
    \
    net-config \
    \
    container-multiple-archives \
"

# Remove special packages from final image.
IMAGE_INSTALL_remove += " ${TPM_TOOLS_PKGS_REMOVE}"

#
# Add logic to disable CURSOR display on Main display or rather one could call it as disable virtual terminal on Main Display.
#
systemd_disable_vt () {
    rm ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/getty.target.wants/getty@tty*.service
}

IMAGE_PREPROCESS_COMMAND:append = " ${@ 'systemd_disable_vt;' if bb.utils.contains('DISTRO_FEATURES', 'systemd', True, False, d) and bb.utils.contains('USE_VT', '0', True, False, d) else ''} "

update_fstab_image() {
    install -d "${IMAGE_ROOTFS}/${datadir}/docker-store"

    cat >> "${IMAGE_ROOTFS}/${sysconfdir}/fstab" <<EOF

tmpfs       ${datadir}/docker-store  tmpfs defaults 0 0

overlay     /var/lib/docker overlay noauto,rw,relatime,lowerdir=/var/lib/docker,upperdir=${datadir}/docker-store/docker,workdir=${datadir}/docker-store/.docker,x-systemd.requires-mounts-for=${datadir}/docker-store

/tmp/docker-data /etc/docker none noauto,bind 0 2

EOF
}

update_fstab_archive() {
    install -d "${IMAGE_ROOTFS}/${datadir}/docker-store"

    cat >> "${IMAGE_ROOTFS}${sysconfdir}/fstab" <<EOF

tmpfs       ${datadir}/docker-store  tmpfs defaults 0 0

${datadir}/docker-store /var/lib/docker none noauto,bind 0 2

/tmp/docker-data /etc/docker none noauto,bind 0 2

EOF
}

# Add the extract_docker_store command only if container-image is
# present in the IMAGE_INSTALL Bitbake variable.
ROOTFS_POSTPROCESS_COMMAND += "${@bb.utils.contains("IMAGE_INSTALL","container-image",  "update_fstab_image;", "", d)}"
ROOTFS_POSTPROCESS_COMMAND += "${@bb.utils.contains("IMAGE_INSTALL","container-archive","update_fstab_archive;", "", d)}"
