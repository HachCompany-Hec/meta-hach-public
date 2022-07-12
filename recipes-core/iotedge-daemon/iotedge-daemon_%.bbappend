FILESEXTRAPATHS_prepend := "${THISDIR}/files:"
SRC_URI += " file://0001-add-state-directory-to-systemD-unit.patch;patchdir=${S}/.. "

# Add static ID tables for the iotedge user/group, since Torizon has the static-IDs feature turned on
USERADD_UID_TABLES += "files/iotedge-static-passwd"
USERADD_GID_TABLES += "files/iotedge-static-group"

# Override useradd/groupadd commands to match the ID in the files above
USERADD_PARAM_${PN} = "-r -u 1001 -g iotedge -G docker -s /bin/false -d ${localstatedir}/lib/iotedge iotedge"
GROUPADD_PARAM_${PN} = "-r -g 1001 iotedge"
