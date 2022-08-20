SUMMARY = "Hach Caisson image"
DESCRIPTION = "Hach Caisson image using Docker with no containers pre-provisioned."

# Set License MIT since this is intended to be PUBLIC on GitHub to comply with Open Source Software licenses we uses
# for this image.
LICENSE = "MIT"

inherit core-image features_check

REQUIRED_DISTRO_FEATURES += "virtualization"

IMAGE_FEATURES += " \
    splash \
    ssh-server-openssh \
    hwcodecs \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
       bb.utils.contains('DISTRO_FEATURES',     'x11', 'x11-base x11-sato', \
                                                       '', d), d)} \
"
ERPC_COMPS ?= ""
ERPC_COMPS_append_mx7ulp = "packagegroup-imx-erpc"

CORE_IMAGE_EXTRA_INSTALL += " \
	packagegroup-core-full-cmdline \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland xterm', '', d)} \
"

#
# NOTE: Not sure what all packages we need to add, adding some googled suggested packages.
#
TPM_TOOLS_PKGS = " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'tpm',  'packagegroup-security-tpm',  '', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'tpm2', 'packagegroup-security-tpm2', '', d)} \
"

# HACH Specific - ALL open source components.
IMAGE_INSTALL += " \
    iperf3 \
    tcpdump \
    tzdata \
    libgpiod \
    libgpiod-tools \
    \
    stress-ng \
    ${TPM_TOOLS_PKGS} \
"

# Remove special packages from final image.
IMAGE_INSTALL_remove += " ${TPM_TOOLS_PKGS_REMOVE}"

systemd_disable_vt () {
    rm ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/getty.target.wants/getty@tty*.service
}

IMAGE_PREPROCESS_COMMAND:append = " ${@ 'systemd_disable_vt;' if bb.utils.contains('DISTRO_FEATURES', 'systemd', True, False, d) and bb.utils.contains('USE_VT', '0', True, False, d) else ''} "
