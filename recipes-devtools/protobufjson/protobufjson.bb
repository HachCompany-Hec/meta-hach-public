DESCRIPTION = "Tool for converting JSON to Google Protocol Buffer binary and vice-versa"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=ed4d61e1545ca34d30c2b7ce47e4bd87"

SRC_URI = "git://github.com/HachCompany-Common/ProtobufJson.git;branch=master;protocol=https \
           file://0001-use-system-protobuf.patch \
           file://0002-do-not-hardcode-compiler-name.patch \
           file://0003-add-json-to-header-conversion.patch \
           file://0004-libproto-v4-upgrade.patch \
           file://0005-consistent-field-naming-convention-update.patch \
           "

SRCREV = "0799936266f73d636bb0d27f532527e1b2862c1f"

DEPENDS += "protobuf"

# We need pkg-config for building with protobuf v4
inherit pkgconfig

# Allow this tool to be built for the build machine, and the SDK
BBCLASSEXTEND = "native nativesdk"

# Source directory where the code will be placed.
S = "${WORKDIR}/git"

do_install() {
    # Install compiled files to usr/bin
    install -D -m 0755 ProtoToJson ${D}${bindir}/ProtoToJson
    install -D -m 0755 JsonToProto ${D}${bindir}/JsonToProto
    ln -s -r ${D}${bindir}/JsonToProto ${D}${bindir}/JsonToHeader
}
