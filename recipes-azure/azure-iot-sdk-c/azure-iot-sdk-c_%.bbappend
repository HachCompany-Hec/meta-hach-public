FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# override the "git" URL with a "gitsm" one instead, so submodules fetch correctly
# also add patches that fix various CMake path issues
SRC_URI = "\
    gitsm://github.com/Azure/azure-iot-sdk-c.git;protocol=https;branch=main \
    file://0001-fix-include-path.diff \
"

# override CMake config for Azure with sastoken support (needed for TPM auth, requires utpm submodule getting fetched)
EXTRA_OECMAKE:append = "\
    -Dhsm_type_sastoken:BOOL=ON \
"

# Remove the provisioning client dep from the generated CMake config file, the upstream provisioning client CMake simply
# does not work. Clients using the SDK just need to pull in provisioning libraries manually.
# removing the dep from the actual IoT SDK build time CMake works too, but that would break builds using the SDK.
do_install:append() {
    # remove the provisioning client dep from the generated CMake config file
    sed -i '/# Make sure the targets which have been exported in some other/,/endforeach()/d' ${D}/usr/lib/cmake/azure_iot_sdks/azure_iot_sdksTargets.cmake
}
