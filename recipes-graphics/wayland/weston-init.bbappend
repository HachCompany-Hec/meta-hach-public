# There is a bug in meta-freescale-distro/recipes-graphics/wayland/weston-init.bbappend that prevents the weston.sh
# script from being installed in derived DISTROs (the bb.utils.filter function expects a space-delimited list, but
# DISTROOVERRIDES is colon-delminited).
do_install:prepend (){
    install -Dm0755 ${WORKDIR}/profile ${D}${sysconfdir}/profile.d/weston.sh
}
