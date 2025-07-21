DESCRIPTION = "Tool for converting JSON to Google Protocol Buffer binary and vice-versa"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=ed4d61e1545ca34d30c2b7ce47e4bd87"

inherit pkgconfig
DEPENDS += "protobuf"

SRC_URI = "\
    git://github.com/HachCompany-Common/ProtobufJson.git;branch=develop;protocol=https"

# SRCREV_protobufjson ?= "${AUTOREV}"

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
