DESCRIPTION = "Startup and config files for use with BCM43XX WIFI and Bluetooth"
FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

RDEPENDS:${PN}:r2101 = "i2c-tools"
RDEPENDS:${PN}:r2102 = "i2c-tools"
RDEPENDS:${PN}:r2103 = "i2c-tools"

COMPATIBLE_MACHINE = "(imx6ul-var-dart|imx7-var-som|imx8mm-var-dart|imx8mn-var-som|imx8mq-var-dart|imx8qm-var-som|imx8qxp-var-som|imx8qxpb0-var-som|imx8mp-var-dart|r2101|r2102|r2103|r9861)"
