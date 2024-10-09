FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += " \
    file://mosquitto.conf \
    file://mosquitto.service \
"

FILES:${PN} += "/etc/avahi/services/mosquitto.service"

do_install:append() {
    install -m 0755 ${WORKDIR}/mosquitto.conf ${D}${sysconfdir}/mosquitto/

    install -d ${D}${sysconfdir}/avahi/services
    install -m 0755 ${WORKDIR}/mosquitto.service ${D}${sysconfdir}/avahi/services/mosquitto.service
}
