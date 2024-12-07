SUMMARY = "TPM 2.0 TSS Bindings for Python"
HOMEPAGE = "https://github.com/tpm2-software/tpm2-pytss"
AUTHOR = "William Roberts <william.c.roberts@intel.com>"
LICENSE = "BSD-2-Clause"
LIC_FILES_CHKSUM = "file://LICENSE;md5=500b2e742befc3da00684d8a1d5fd9da"

# SRC_URI = "https://files.pythonhosted.org/packages/0f/e7/1680ec28f41196fb8adc0a2b2dc1e16d383b25446402dc83d158f3191d8b/tpm2-pytss-2.1.0.tar.gz"
SRC_URI[md5sum] = "a629a192cd5a42b8d1e7ffab391de231"
SRC_URI[sha256sum] = "5b5b4b1456fdc1aeef3d2c3970beaa078c8f7f2648c97a69bcf60c5a2f95c897"

PYPI_PACKAGE = "tpm2-pytss"

S = "${WORKDIR}/tpm2-pytss-2.1.0"

RDEPENDS_${PN} += ""
DEPENDS += " \
	python3-pkgconfig-native python3-pycparser-native python3-packaging-native python3-asn1crypto-native python3-cryptography-native \
	pkgconfig-native libtss2-dev libtss2 \
"

inherit pypi setuptools3
