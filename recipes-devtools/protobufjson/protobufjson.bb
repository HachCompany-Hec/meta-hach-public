DESCRIPTION = "Tool for converting JSON to Google Protocol Buffer binary and vice-versa"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=ed4d61e1545ca34d30c2b7ce47e4bd87"

inherit pkgconfig
DEPENDS += "protobuf"

# Include the gitsha class to log the git commit hash of the project's source code, '/etc/gitsha/<recipe_name>' file be
# created with the commit hash.
inherit gitsha

FW_BRANCH:protobufjson ??= "${@d.getVar("PROTOBUF_JSON_BRANCH") or 'develop'}"

SRC_URI = "git://github.com/HachCompany-Common/ProtobufJson.git;branch=${FW_BRANCH:${BPN}};protocol=https"

SRCREV = "${@d.getVar("PROTOBUF_JSON_COMMIT") or '${AUTOREV}'}"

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
