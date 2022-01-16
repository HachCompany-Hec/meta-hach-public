FILESEXTRAPATHS_prepend := "${THISDIR}/${BPN}:"

SRC_URI += " \
    file://NetworkManager.conf \
    file://10-ethernet1.network \
"

# NOTE: Toradex put their special network connection profile file in to this location "/usr/lib/NetworkManager/conf.d"
#       They are adding this specila file here so that udev rule does not create default ethernet profile under /etc

do_install_append() {
    # Install Network Manager CONF file to unmanage 'Ethernet-1'. We will use this port for DHCP server on it for device
    # conenctions.
    install -m 0644 ${WORKDIR}/NetworkManager.conf ${D}${sysconfdir}/NetworkManager/

    # Network 1 / Ethernet 1 - Dedicated DHCP Enternet port for external device connection.
    rm -f ${D}${sysconfdir}/NetworkManager/system-connections/network1.nmconnection
    install -d ${D}${sysconfdir} ${D}${sysconfdir}/systemd/network
    install -m 0644 ${WORKDIR}/10-ethernet1.network ${D}${sysconfdir}/systemd/network/
}
