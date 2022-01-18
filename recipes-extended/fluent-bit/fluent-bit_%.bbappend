# New Link --> https://github.com/fluent/fluent-bit/archive/refs/tags/v1.8.9.tar.gz
# Old Link --> http://fluentbit.io/releases/1.8/fluent-bit-${PV}.tar.gz
SRC_URI = "\
           https://github.com/fluent/fluent-bit/archive/refs/tags/v${PV}.tar.gz \
           file://0001-onigmo-fix-cross-compiling-issue.patch \
           file://fluent-bit.service \
           file://fluent-bit.conf \
           "

SRC_URI[md5sum] = "d8b8fbac45d1699fe427676ef894894b"
SRC_URI[sha256sum] = "0aafce9d74cf392955dcd1866df30f4bc02492c815595969eb5c09088201215b"
