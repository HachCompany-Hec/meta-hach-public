DESCRIPTION = "Tool for converting JSON to Google Protocol Buffer binary and vice-versa"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=ed4d61e1545ca34d30c2b7ce47e4bd87"

inherit pkgconfig
DEPENDS += "protobuf"

# Use global blogic branch/commit if a package-specific branch or commit are not specified
#
# NOTE: We cannot use variables in the variable name (eg. 'FW_BRANCH:${BPN} = ...'), due to the order yocto does
#       variable replacement
#
FW_BRANCH:protobufjson ??= "${FW_BRANCH}"
FW_COMMIT:protobufjson ??= "${FW_COMMIT}"

SRC_URI = "\
    git://github.com/HachCompany-Common/ProtobufJson.git;branch=${FW_BRANCH:${BPN}};protocol=https"

# Use Yocto runtime variable to set the commit hash for the business logic firmware. It is set to AUTOREV at Distro
# level as default, but we do change it to a specific commit hash for a release, hence the use of the runtime variable
# here.
SRCREV_protobufjson = "${FW_COMMIT:${BPN}}"

# Source directory where the code will be placed.
S = "${WORKDIR}/git"

do_install() {
    # Install compiled files to usr/bin
    install -D -m 0755 ProtoToJson ${D}${bindir}/ProtoToJson
    install -D -m 0755 JsonToProto ${D}${bindir}/JsonToProto
    ln -s -r ${D}${bindir}/JsonToProto ${D}${bindir}/JsonToHeader
}

# Allow this tool to be built for the build machine, and the SDK
BBCLASSEXTEND = "native nativesdk"
