#
# Known issue fix suggested by --> https://www.mail-archive.com/yocto@lists.yoctoproject.org/msg05808.html
#                                  -----------------------------------------------------------------------
#
# Original --> EXTRA_OECONF += "--enable-static --with-udevrulesdir=${base_prefix}/lib/udev/rules.d/"
#
EXTRA_OECONF += "--enable-static --with-udevrulesdir=${nonarch_base_libdir}/lib/udev/rules.d/"


# Original --> FILES_${PN} = "${libdir}/udev ${base_prefix}/lib/udev"
FILES_${PN} = "${libdir}/udev ${nonarch_base_libdir}/lib/udev"
