# Common settings for the Noto Sans CJK per-language variable font recipes. A recipe sets NOTO_CJK_LANG (sc, tc, jp or kr) and the 'font' checksum.
require noto-sans.inc

HOMEPAGE = "https://github.com/notofonts/noto-cjk"
LIC_FILES_CHKSUM = "file://noto-cjk-LICENSE-${PV};md5=55719faa0112708e946b820b24b14097"

NOTO_CJK_LANG_UPPER = "${@d.getVar('NOTO_CJK_LANG').upper()}"

# Commit of the noto-cjk 'Sans${PV}' tag. The CJK release zips are 260MB+, so the per-language variable font is fetched
# directly from the repository instead.
NOTO_CJK_SRCREV = "523d033d6cb47f4a80c58a35753646f5c3608a78"
NOTO_CJK_RAW = "https://raw.githubusercontent.com/notofonts/noto-cjk/${NOTO_CJK_SRCREV}"

# Raw files carry no version in their name, so add one to keep DL_DIR entries distinct across upgrades.
SRC_URI = " \
    ${NOTO_CJK_RAW}/Sans/Variable/OTF/Subset/NotoSans${NOTO_CJK_LANG_UPPER}-VF.otf;name=font;subdir=${BP};downloadfilename=NotoSans${NOTO_CJK_LANG_UPPER}-VF-${PV}.otf \
    ${NOTO_CJK_RAW}/LICENSE;name=license;subdir=${BP};downloadfilename=noto-cjk-LICENSE-${PV} \
"
SRC_URI[license.sha256sum] = "6a73f9541c2de74158c0e7cf6b0a58ef774f5a780bf191f2d7ec9cc53efe2bf2"

NOTO_FONT_DIR = "${datadir}/fonts/opentype/noto-sans-${NOTO_CJK_LANG}"

do_install() {
    install -d ${D}${NOTO_FONT_DIR}
    install -m 0644 ${S}/NotoSans${NOTO_CJK_LANG_UPPER}-VF-${PV}.otf \
        ${D}${NOTO_FONT_DIR}/NotoSans${NOTO_CJK_LANG_UPPER}-VF.otf
}
