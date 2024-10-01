FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += " \
    file://mosquitto.tmpl \
    file://mosquitto.service \
    file://load_blogic_config.conf \
"

# depends on blogic for config files
RDEPENDS:${PN} += " blogic"

FILES:${PN} += " \
    /etc/avahi/services/mosquitto.service \
    /etc/systemd/system/mosquitto.service.d/* \
    "

do_install:append() {
    install -m 0755 ${WORKDIR}/mosquitto.tmpl ${D}${sysconfdir}/mosquitto/

    # install avahi .service file
    install -D -m 0755 ${WORKDIR}/mosquitto.service ${D}${sysconfdir}/avahi/services/mosquitto.service

    # install systemd .service file
    install -D -m 0755 -t ${D}${sysconfdir}/systemd/system/mosquitto.service.d/ ${WORKDIR}/load_blogic_config.conf
}
