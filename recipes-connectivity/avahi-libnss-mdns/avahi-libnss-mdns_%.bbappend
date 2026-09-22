FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# This append patches libnss-mdns to disable reverse lookups in non-minimal mode. We currently use the
# maximal version of mDNS to avoid static DNS authority checks with every mDNS resolve, but that causes
# reverse lookups to always use mDNS and break when it fails. That means anything using gethostbyaddr
# won't work. So, just have maximal libnss-mdns do the same thing as minimal with this patch.
SRC_URI += "file://0001-disable-non-local-reverse-lookups-for-non-minimal.patch"
