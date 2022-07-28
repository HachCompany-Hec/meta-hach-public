FILESEXTRAPATHS_prepend := "${THISDIR}/files:"

# NOTE: We need to add this UDEV rule let Linux system knows that "Ethernet1" NIC is excluded from NetworkManager
#       services. By default All NICs are managed by NetworkManager services (command line - nmcli). If NetworkManager
#       manages the available NICs (... in this case Ethernet0 and Ethernet1) then if we set 'systemd-networkd' rule
#       under '/etc/systemd/network/10-Ethernet1.network' file for enabling DHCP server on this NIC then NetworkManager
#       will prohibit systemd-networkd to start DHCP server on this NIC.
#
#       So, First we need to set UDEV rule where this NIC is excluded from NetworkManager as "MANAGED" NIC. This will
#       let NetworkManager to set it as "UN-MANAGED" NIC and this way NetworkManager will not interfear with
#       'systemd-networkd' service who will manage DHCP server on this NIC.
SRC_URI_append = " \
    file://99-exculdeEthernet1FromNM.rules \
"

do_install_append () {
    install -m 0644 ${WORKDIR}/99-exculdeEthernet1FromNM.rules ${D}${sysconfdir}/udev/rules.d/
}
