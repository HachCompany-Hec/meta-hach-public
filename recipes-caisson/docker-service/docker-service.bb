DESCRIPTION = "Provides network docker-compose to initialize and start containers."
LICENSE = "CLOSED"

FILESEXTRAPATHS_prepend := "${THISDIR}/${BPN}:"

inherit systemd

SRC_URI = "\
    file://docker-compose.service \
    file://docker-compose.yml \
    file://script.sh \
"

#SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE_${PN} = "docker-compose.service"

do_install()  {

    install -d ${D}${base_prefix}/opt/hach/docker/compose
    install -m 0755 ${WORKDIR}/docker-compose.yml ${D}${base_prefix}/opt/hach/docker/compose

    install -d ${D}${base_prefix}/opt/hach/docker/images
    install -m 0755 ${WORKDIR}/script.sh ${D}${base_prefix}/opt/hach/docker/images

    install -d ${D}/${systemd_unitdir}/system
    install -m 0644 ${WORKDIR}/docker-compose.service ${D}/${systemd_unitdir}/system
}

FILES_${PN} = "\
    ${base_prefix}/opt/hach/* \
    ${systemd_unitdir}/system/docker-compose.service \
"

