# HEC platform distro, based on fsl-imx-xwayland

include conf/distro/fsl-imx-xwayland.conf

MACHINEOVERRIDES =. "hach-common:"

# the freescale layer removes the default DISTROOVERRIDES, so we need to add it back here
DISTROOVERRIDES:append = ":${DISTRO}"

# This qemuall override was used to force qemu overrides (a MACHINEOVERRIDE) to take priority over the distro override.
# By default, yocto gives priority to the distro override. Now that we have split the NPD-specific recipes and bbappends
# into their own layers, the distro overrides are no longer needed and we might be able to revert this and use the
# standard :qemuall override.
DISTROOVERRIDES:append:qemuall = ":${DISTRO}-qemu"

DISTRO_FEATURES:append = " tpm virtualization"
DISTRO_FEATURES:remove = " 3g"

# ptest was added to oe-core's DISTRO_FEATURES_DEFAULTS as part of the
# wrynose upgrade. We don't ship ptest packages/infrastructure on this
# production controller image, and enabling it surfaces upstream recipe
# ptest-build issues (e.g. curl-8.19.0's do_compile_ptest_base fails to
# link) that are unrelated to what we actually build/ship, so opt out.
DISTRO_FEATURES:remove = " ptest"

# Kiosk browser for the local UI; remote clients are unaffected. One of:
#   "chromium"  - Chromium on Weston (default). Weston also provides the optional RDP screen share.
#   "wpewebkit" - WPE WebKit (hach-kiosk, WPE Platform API) drawing through DRM/KMS; no Weston, so no RDP.
#   "none"      - no local browser, Weston kept.
# Each product's distro file (conf/distro/<product>-sw.conf) sets its default with "?="; local.conf can force one. The
# "nochrome" DISTRO_FEATURE maps to "none".
HACH_BROWSER ??= "${@bb.utils.contains('DISTRO_FEATURES', 'nochrome', 'none', 'chromium', d)}"

# Fail the build on any other HACH_BROWSER value.
INHERIT += "hach-browser-check"

# Packages that implement HACH_BROWSER; product packagegroups add ${HACH_BROWSER_PKGS} to their image.
HACH_BROWSER_PKGS = "${@{'chromium': 'chromium-ozone-wayland', \
                         'wpewebkit': 'hach-kiosk'}.get(d.getVar('HACH_BROWSER'), '')}"

# systemd unit of the HACH_BROWSER kiosk, empty for "none". hec-supervisory supervises it and records it as
# KIOSK_SERVICE in /etc/default/hach-browser for scripts that start the kiosk; blogic skips it in device mode.
HACH_BROWSER_SERVICE = "${@{'chromium': 'chromium.service', \
                            'wpewebkit': 'hach-kiosk.service'}.get(d.getVar('HACH_BROWSER'), '')}"

# "1" when the image has Weston. Image recipes gate Weston and its X11/RDP extras on this, not on the "wayland"
# DISTRO_FEATURE, which must stay: WPE WebKit uses Wayland between its own processes.
HACH_WESTON = "${@'0' if d.getVar('HACH_BROWSER') == 'wpewebkit' else '1'}"

# meta-webkit's bubblewrap 0.8.0 (the WPE sandbox) shadows meta-oe's 0.11.2 and fails under GCC 15's C23 default.
PREFERRED_VERSION_bubblewrap ?= "0.11.%"

# Packages added to all images (including core-image-minimal)
IMAGE_INSTALL:append = " modemmanager networkmanager"
IMAGE_INSTALL:remove = " ofono connman connman-gnome connman-client"

# Completely remove timesyncd package, which can prevent chronyd from starting in certain cases. This is a workaround
# solution for HEC-1320. The chronyd recipe attempts to disable the timesyncd service, but fails if another recipe has a
# first-boot script (eg. blogic). Since it fails to disable timesyncd, chronyd doesn't start on first boot.
PACKAGECONFIG:remove:pn-systemd = "timesyncd"

INIT_MANAGER = "systemd"

# Use latest libgpiod version 2.2.% instead of 1.6.4, which is default set by Variscite.
PREFERRED_VERSION_libgpiod:qemuall = "2.2.4"
PREFERRED_VERSION_libgpiod:var-som = "2.2.4"

# Use the non-imx version of QEMU, since the imx one fails to build on the host
PREFERRED_VERSION_qemu-system-native:qemuall = "8.2.1"

# Disable fallback DNS servers, which can cause performance issues when public internet access is not available and may
# not be desired on a user network. Also enable SystemD core dump handling.
PACKAGECONFIG:append:pn-systemd = " no-dns-fallback coredump"

# Include special dev-only (no runtime) packages in the SDK
TOOLCHAIN_TARGET_TASK:append = " \
    cppzmq-dev \
    valijson-dev \
    protobuf-staticdev \
    azure-iot-sdk-c-staticdev \
    magic_enum-dev \
    etl-dev \
    sqlitecpp-dev \
    sqlitecpp-staticdev \
    libmodbus-dev \
"

# Include build-time dependencies for Hach software in the SDK
TOOLCHAIN_HOST_TASK:append = " \
    nativesdk-make \
    nativesdk-protobufjson \
    nativesdk-libgl-mesa \
    nativesdk-protobuf-dev \
    nativesdk-protobuf-compiler \
    nativesdk-magic_enum-dev \
    nativesdk-clang-tools \
    nativesdk-clang-format \
    nativesdk-clang-tidy \
"

# Add static user/group ID files for the specific product distro we are building
USERADD_UID_TABLES:append = " files/${DISTRO}/passwd files/${DISTRO}/private_passwd"
USERADD_GID_TABLES:append = " files/${DISTRO}/group files/${DISTRO}/private_group"

# Build extra mesa drivers in the native recipe, so they end up in the SDK. gallium-llvm builds most newer nvidia/radeon
# drivers, but call out r600 and virtual GL too. Without these, running QEMU from the SDK with graphics will fall back
# to limited software rendering.
# Note: as of the mesa version in this wrynose-based release, the standalone "r600"/"virgl" PACKAGECONFIG
# options no longer exist - the r600 and virgl gallium drivers are now pulled in via the "amd" and "virtio"
# PACKAGECONFIG options instead (see GALLIUMDRIVERS in mesa.inc).
PACKAGECONFIG:append:pn-nativesdk-mesa = " gallium-llvm amd virtio"

# Disable x11 support in vim - it causes a build fail since gtk is set up for wayland and does not install gdk/gdkx.h
PACKAGECONFIG:remove:pn-vim = " x11 "

# Enable readline support in sqlite - this is needed for better terminal support (eg. keyboard arrow keys)
PACKAGECONFIG:append:pn-sqlite3 = " readline"

# Include a /etc/buildinfo file on the rootfs with build info (eg. image name). Additional variables can be added below.
INHERIT += "image-buildinfo"
IMAGE_BUILDINFO_VARS:append = " DATETIME DISTRO_NAME IMAGE_BASENAME MACHINE TUNE_PKGARCH" 
IMAGE_BUILDINFO_VARS:append = " MACHINE_FEATURES DISTRO_FEATURES COMMON_FEATURES IMAGE_FEATURES"
IMAGE_BUILDINFO_VARS:append = " TUNE_FEATURES TARGET_FPU"

# Use the custom SDK path for the HEC build system.
# 'SDKPATH = "/opt/hachdev/sdk/hec/${PROJECT}/target"' i.e. defined at 'sources/meta-hach-public/conf/machine/hec.inc'
SDKPATHINSTALL = "${SDKPATH}"

# Layer "meta-python-ai" support
#
#   - "scipy" & "scikit-learn" support needed for Data-model execution, Data science team at HACH use these 2 python
#     libs and modules heavily to train model that runs on target. As of PoR, Hach Data science team will use these pkgs
#     hence we neee to add this "meta-python-ai" layer for all HEC based machine. If respective Machine does not add any
#     of these packages to their image then it does not affect their image. Just a later in their build system.
#
FORTRAN:forcevariable = ",fortran"
RUNTIMETARGET:append:pn-gcc-runtime = " libquadmath"
HOSTTOOLS += "gfortran"

# SBOM (Software Bill of Materials) generation [https://github.com/HachCompany-Common/meta-cyclonedx/tree/scarthgap]
INHERIT += "cyclonedx-export"
CYCLONEDX_EXPORT_DIR = "${DEPLOY_DIR}/${PN}/cyclonedx-export"
CYCLONEDX_SPEC_VERSION = "1.6"
CYCLONEDX_RUNTIME_PACKAGES_ONLY = "1"
CYCLONEDX_ADD_VULN_TIMESTAMPS = "0"
CYCLONEDX_ADD_COMPONENT_SCOPES = "0"
CYCLONEDX_ADD_COMPONENT_LICENSES = "1"

# Bitbake command line variables to allow CI to control the build parameters.
BLOGIC_BRANCH ??= "develop"
BLOGIC_COMMIT ??= "${AUTOREV}"

# Protobuf to Json converter, used by blogic to convert protobuf messages to JSON.
PROTOBUF_JSON_BRANCH ??= "develop"
PROTOBUF_JSON_COMMIT ??= "${AUTOREV}"

# Show FW_BRANCH and FW_COMMIT to bitbake stdout on console (TODO: remove this once we have a better way to show this)
BUILDCFG_VARS:append = " \
    BLOGIC_BRANCH \
    BLOGIC_COMMIT \
    \
    PROTOBUF_JSON_BRANCH \
    PROTOBUF_JSON_COMMIT \
"
