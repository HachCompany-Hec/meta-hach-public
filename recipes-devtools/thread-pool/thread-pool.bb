SUMMARY = "BS::thread_pool - A fast, lightweight C++17/20/23 thread pool library"
DESCRIPTION = "Header-only thread pool library for high-performance computing."
HOMEPAGE = "https://github.com/HachCompany-Common/thread-pool"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE.txt;md5=bc85abda8360c599e3d6106d6eec792e"

SRC_URI = "git://github.com/HachCompany-Common/thread-pool.git;protocol=https;branch=master"
SRCREV = "aa3fbfbe80762fe3ac90e2bf05e153b92536277a"

S = "${WORKDIR}/git"

inherit allarch

CXXFLAGS += "-std=c++20"

# See https://github.com/HachCompany-Common/thread-pool/blob/master/README.md#native-extensions
# EXTRA_OECMAKE += "-DBS_THREAD_POOL_NATIVE_EXTENSIONS=1"
#
# See https://github.com/HachCompany-Common/thread-pool/blob/master/README.md#testing-the-library
# EXTRA_OECMAKE += "-DBS_THREAD_POOL_TEST_IMPORT_MODULE=1"

PROVIDES += "thread-pool"

# No-op: Header-only library, nothing to compile for the library itself.
do_compile() {
}

do_install() {
    # Install header and module files to /usr/include
    install -d ${D}${includedir}
    install -m 0644 ${S}/include/BS_thread_pool.hpp ${D}${includedir}/BS_thread_pool.hpp
    install -d ${D}${includedir}/modules
    install -m 0644 ${S}/modules/BS.thread_pool.cppm ${D}${includedir}/modules/BS.thread_pool.cppm
}

do_install:append() {
    install -d ${D}${docdir}/${PN}
    echo "To use C++20 module, compile with: ${CXX} -fmodules-ts -std=c++20 -fmodule-file=BS.thread_pool=${includedir}/modules/BS.thread_pool.cppm" > ${D}${docdir}/${PN}/README
}

PACKAGES = "${PN} ${PN}-dev"
FILES:${PN} = ""
FILES:${PN}-dev = "${includedir} ${includedir}/modules ${docdir}"
RDEPENDS:${PN} = ""
RDEPENDS:${PN}-dev = ""
