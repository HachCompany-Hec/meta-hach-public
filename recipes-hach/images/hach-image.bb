SUMMARY = "Hach Image with ONLY OSS (Open Source Software)."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software)."

inherit core-image

# The Weston compositor and its X11 extras are only installed when the kiosk browser needs them (HACH_WESTON, derived
# from HACH_BROWSER in meta-hach-public/conf/distro/hec.inc). With HACH_BROWSER = "wpewebkit", hach-kiosk drives the
# display itself through DRM/KMS.
CORE_IMAGE_EXTRA_INSTALL += " \
    \
    packagegroup-hach \
    \
    ${@oe.utils.conditional('HACH_WESTON', '1', \
        bb.utils.contains('DISTRO_FEATURES', 'x11', 'xterm', '', d) + ' ' + \
        bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland', '', d) + ' ' + \
        bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston-init', '', d), '', d)} \
"

# Root always has a password; allowing empty passwords makes sshd try an empty
# password through PAM on every login, adding a ~1-2s fail delay.
EXTRA_IMAGE_FEATURES:remove = "allow-empty-password"

IMAGE_FEATURES += " \
    package-management \
    splash \
    ssh-server-openssh \
    hwcodecs \
    allow-root-login \
    ${@oe.utils.conditional('HACH_WESTON', '1', \
        bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston', \
            bb.utils.contains('DISTRO_FEATURES', 'x11', 'x11-base x11-sato', '', d), d), '', d)} \
"

IMAGE_INSTALL += " \
    hec-preinit \
    cpufrequtils \
    openssh-sftp-server \
    ca-certificates \
    tzdata \
    expect \
    gdbserver \
    udev-extraconf \
    mtd-utils \
    curl \
    socat \
    e2fsprogs-mke2fs \
    e2fsprogs-e2fsck \
    \
    u-boot-variscite \
"

# Mount / read-only. Anything that must be written at runtime has to live on tmpfs (/var/volatile,
# /run), the data partition (/opt/hach/data), or be generated at build time. With this feature,
# do_rootfs fails if any package has an on-target postinst that is not delayed to first boot.
IMAGE_FEATURES += "read-only-rootfs"

# Ship the rootfs as a zstd-compressed squashfs. It is flashed raw into the rootfs partition (wic and
# swupdate), and u-boot and the kernel both need zstd squashfs support to read it.
IMAGE_FSTYPES += "squashfs-zst"
EXTRA_IMAGECMD:squashfs-zst = "-Xcompression-level 19"

# hec-preinit mounts a tmpfs overlay over the read-only rootfs and then execs the real init, so it takes
# the place of /sbin/init with the original kept as /sbin/init.orig. The root fstab entry is dropped so
# systemd doesn't remount the overlay read-only.
ROOTFS_POSTPROCESS_COMMAND += "hec_install_preinit;"
hec_install_preinit() {
    mv ${IMAGE_ROOTFS}${base_sbindir}/init ${IMAGE_ROOTFS}${base_sbindir}/init.orig
    mv ${IMAGE_ROOTFS}${base_sbindir}/hec-preinit ${IMAGE_ROOTFS}${base_sbindir}/init
    sed -i -e '\|^[^#[:space:]]\+[[:space:]]\+/[[:space:]]|d' ${IMAGE_ROOTFS}${sysconfdir}/fstab
}

# Add extra Yocto image features useful for debugging
IMAGE_FEATURES += " \
    bash-completion-pkgs \
    tools-debug \
"

# Add extra packages useful for debugging
IMAGE_INSTALL += " \
    packagegroup-core-full-cmdline \
    \
    htop \
    iftop \
    \
    iperf3 \
    tcpdump \
    tcf-agent \
    \
    screen \
    \
    libgpiod-tools \
    \
    rsync \
    strace \
    stress-ng \
    curl \
    dosfstools \
    nmap \
    \
    ldd \
    ltrace \
    \
    spitools \
    i2c-tools \
    memtester \
    \
    quota \
    \
    vim \
"

# Disable syslog, since we are using systemd-journald
IMAGE_INSTALL:remove = " sysklogd busybox-syslogd rsyslog syslog-ng"

# build debugfs archive (not part of rootfs or final image)
IMAGE_GEN_DEBUGFS = "1"
IMAGE_FSTYPES_DEBUGFS = "tar.bz2"

#
# Add logic to disable CURSOR display on Main display or rather one could call it as disable virtual terminal on Main Display.
#
systemd_disable_vt () {
    rm -f ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/getty.target.wants/getty@tty*.service
}

IMAGE_PREPROCESS_COMMAND:append = " ${@ 'systemd_disable_vt;' if bb.utils.contains('DISTRO_FEATURES', 'systemd', True, False, d) and bb.utils.contains('USE_VT', '0', True, False, d) else ''} "

COMPATIBLE_MACHINE = "(imx8mp-var-dart|mx8-nxp-bsp|mx9-nxp-bsp)"

IMAGE_POSTPROCESS_COMMAND += "fix_filename"

fix_filename(){
    ln -f -s ${DEPLOY_DIR_IMAGE}/${PN}-${PROJECT}.rootfs.tar.zst ${DEPLOY_DIR_IMAGE}/${PN}-${MACHINE}.rootfs.tar.zst
    ln -f -s ${DEPLOY_DIR_IMAGE}/${PN}-${PROJECT}.rootfs.squashfs-zst ${DEPLOY_DIR_IMAGE}/${PN}-${MACHINE}.rootfs.squashfs-zst
}
