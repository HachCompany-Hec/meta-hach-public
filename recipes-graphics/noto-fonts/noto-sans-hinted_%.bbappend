# The release zip carries Noto Sans as hinted/ttf, unhinted/ttf, unhinted/otf, full/ttf and full/otf. meta-noto's
# noto-fonts class installs every one of them into the same directory, so the package ends up with whichever .ttf was
# found last plus the unhinted full/otf, which WebKit then picks. Install the hinted TrueType set only.
do_install:append() {
    rm -f ${D}${FONT_INSTALL_DIR}/*
    install -m 0644 ${S}/NotoSans/hinted/ttf/*.ttf ${D}${FONT_INSTALL_DIR}
}
