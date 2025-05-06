#
# Append Transcend SMARTQuery patch (see https://github.com/transcend-information/RaspberryPi_NVIDIAJetson-SDcard-SMARTQuery/tree/main)
#
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += "file://001-smart-query.patch"

# Ignore 'Missing Upstream-Status' ERROR
ERROR_QA:remove = "patch-status"
