FILESEXTRAPATHS_prepend := "${THISDIR}/${BPN}:"

SRC_URI += "file://10-ethernet1.network"

# NOTE: Toradex put their special network connection profile file in to this location "/usr/lib/NetworkManager/conf.d"
#       They are adding this specila file here so that udev rule does not create default ethernet profile under /etc

do_install_append() {
    # Network 0 / Ethernet 0 - Dedicated for incoming Internet connection to device.

    # Network 1 / Ethernet 1 - Dedicated DHCP Enternet port for external device connection.
    #rm -f ${D}${sysconfdir}/NetworkManager/system-connections/network1.nmconnection
    install -d ${D}${sysconfdir} ${D}${sysconfdir}/systemd/network
    install -m 0644 ${WORKDIR}/10-ethernet1.network ${D}${sysconfdir}/systemd/network/
}
