SUMMARY = "TPM 2.0 TSS Bindings for Python"
HOMEPAGE = "https://github.com/tpm2-software/tpm2-pytss"
AUTHOR = "William Roberts <william.c.roberts@intel.com>"
LICENSE = "BSD-2-Clause"
LIC_FILES_CHKSUM = "file://LICENSE;md5=500b2e742befc3da00684d8a1d5fd9da"

SRC_URI[md5sum] = "069a02c99d3203fada940c3dd43b699c"
SRC_URI[sha256sum] = "b8f15473422f377f59c7217dcd1479165cce62dfa33934ec976a278baf2e9efe"

PYPI_PACKAGE = "tpm2-pytss"

S = "${WORKDIR}/tpm2-pytss-2.2.1"

RDEPENDS_${PN} += ""
DEPENDS += " \
	python3-pkgconfig-native python3-pycparser-native python3-packaging-native python3-asn1crypto-native python3-cryptography-native \
	pkgconfig-native libtss2-dev libtss2 \
"

inherit pypi setuptools3
