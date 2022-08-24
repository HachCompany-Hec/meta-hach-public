# Do not install ~500 MB worth of samples to /opt/imx-gpu-sdk directory.
do_install () {
    install -d "${D}/opt/${PN}"
}
