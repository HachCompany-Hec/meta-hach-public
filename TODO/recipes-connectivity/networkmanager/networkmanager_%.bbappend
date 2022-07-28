FILESEXTRAPATHS_prepend := "${THISDIR}/${BPN}:"

SRC_URI += " \
    file://NetworkManager.conf \
    file://10-ethernet1.network \
"

# NOTE: Toradex put their special network connection profile files in to this location "/usr/lib/NetworkManager/conf.d"
#       They are adding this special files there so that udev rule does not create default ethernet profile under /etc
#
#       We need to Add 'NetworkManager.conf' file to '/etc/NetworkManager' to let NetworkManager knows that 'Ethernet1'
#       is set as UNMANAGED and exclude from NetworkManager so that 'systemd-networkd' service can use it to enable
#       DHCP server on this NIC for devices/sensors connection.

do_install_append() {
    # Install Network Manager CONF file to unmanage 'Ethernet-1'. We will use this port for DHCP server on it for device
    # conenctions.
    install -m 0644 ${WORKDIR}/NetworkManager.conf ${D}${sysconfdir}/NetworkManager/

    # Network 1 / Ethernet 1 - Dedicated DHCP Enternet port for external device connection.
    #
    # NOTE: Toradex layer install 'network1.nmconnection' NetworkManager connection profile. We need to remove  it in
    #       order to enable DHCP server managed by 'systemd-networkd' service.
    #
    #       Then, install "10-ethernet1.network" file in order for 'systemd-networkd' systemd-network service to enables
    #       the DHCP server.
    rm -f ${D}${sysconfdir}/NetworkManager/system-connections/network1.nmconnection
    install -d ${D}${sysconfdir} ${D}${sysconfdir}/systemd/network
    install -m 0644 ${WORKDIR}/10-ethernet1.network ${D}${sysconfdir}/systemd/network/
}
