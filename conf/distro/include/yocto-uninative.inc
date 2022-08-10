#
# This include points at uninative tarballs generated and maintained
# by the Yocto Project. These file can be included by distros if they
# want to use/maintain a unified sstate feed for native/cross artefacts
# rather than the feeds having native/cross artefacts which are specific
# to the distro running on the build machine.
#
# HACH - We are pointing to version 3.6 for Hardknott version so that we cna build few recipes that depends on little
#        minor version update to GLIBCXX compared to version 3.5. DO REMEMBER that this is just runtime GLIBCXX for
#        BITBAKE engine.
#

UNINATIVE_MAXGLIBCVERSION = "2.35"

# HACH - Raised version 3.6 from 3.5 and all SHA below.
UNINATIVE_VERSION = "3.6"

UNINATIVE_URL ?= "http://downloads.yoctoproject.org/releases/uninative/${UNINATIVE_VERSION}/"
UNINATIVE_CHECKSUM[aarch64] ?= "d64831cf2792c8e470c2e42230660e1a8e5de56a579cdd59978791f663c2f3ed"
UNINATIVE_CHECKSUM[i686] ?= "2f0ee9b66b1bb2c85e2b592fb3c9c7f5d77399fa638d74961330cdb8de34ca3b"
UNINATIVE_CHECKSUM[x86_64] ?= "9bfc4c970495b3716b2f9e52c4df9f968c02463a9a95000f6657fbc3fde1f098"
