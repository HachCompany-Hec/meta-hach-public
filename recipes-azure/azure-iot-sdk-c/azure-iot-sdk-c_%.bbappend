FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# override the "git" URL with a "gitsm" one instead, so submodules fetch correctly
# also add patches that fix various CMake path issues
SRC_URI = "\
    gitsm://github.com/Azure/azure-iot-sdk-c.git;protocol=https;branch=main \
    file://0001-fix-include-path.diff \
    file://0002-fix-sample-hardcoded-include-path.diff \
"

# override CMake config for Azure with sastoken support (needed for TPM auth, requires utpm submodule getting fetched)
# also enable samples, to get the TPM provisioning tool built
EXTRA_OECMAKE:append = "\
    -Dhsm_type_sastoken:BOOL=ON \
    -Dskip_samples:BOOL=OFF \
"

# Remove the provisioning client dep from the generated CMake config file, the upstream provisioning client CMake simply
# does not work. Clients using the SDK just need to pull in provisioning libraries manually.
# removing the dep from the actual IoT SDK build time CMake works too, but that would break builds using the SDK.
do_install:append() {
    # remove the provisioning client dep from the generated CMake config file
    sed -i '/# Make sure the targets which have been exported in some other/,/endforeach()/d' ${D}/usr/lib/cmake/azure_iot_sdks/azure_iot_sdksTargets.cmake

    # install the TPM provisioning tool so it can be used on-target for getting devices into Azure IoT Hub.
    install -D -m 0755 ${B}/provisioning_client/tools/tpm_device_provision/tpm_device_provision ${D}${bindir}/tpm_device_provision
}

# "=+" is a thing and means prepend, so this package picks up tpm_device_provision before the main package does
PACKAGES =+ "${PN}-tpm-provisioning-tool"
FILES:${PN}-tpm-provisioning-tool += "${bindir}/tpm_device_provision"
