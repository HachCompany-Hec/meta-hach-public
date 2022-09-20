# remove systemd-networkd, since NetworkManager is used to manage networks,
# and it interferes with Docker networking.

PACKAGECONFIG:remove += "networkd"
