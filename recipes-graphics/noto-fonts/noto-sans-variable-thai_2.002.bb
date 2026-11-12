require noto-sans.inc

SUMMARY = "Google Noto Sans Thai variable font"
HOMEPAGE = "https://github.com/notofonts/thai"
LIC_FILES_CHKSUM = "file://OFL.txt;md5=d7c94b25f07127276c3e513f9f9d2b33"

SRC_URI = "https://github.com/notofonts/thai/releases/download/NotoSansThai-v${PV}/NotoSansThai-v${PV}.zip;subdir=${BP}"
SRC_URI[sha256sum] = "af889cc673fc714060ce5e4e088fbad32aa4c0571a19958efeaff128a22da485"

NOTO_FONT_FILES = "NotoSansThai/googlefonts/variable/*.ttf"
