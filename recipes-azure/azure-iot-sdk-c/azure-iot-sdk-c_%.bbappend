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
