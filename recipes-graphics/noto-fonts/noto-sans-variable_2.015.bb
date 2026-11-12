require noto-sans.inc

SUMMARY = "Google Noto Sans variable fonts for Latin, Greek and Cyrillic"
HOMEPAGE = "https://github.com/notofonts/latin-greek-cyrillic"
LIC_FILES_CHKSUM = "file://OFL.txt;md5=ead60c8cdf357c455cf69725c35c3b2d"

SRC_URI = "https://github.com/notofonts/latin-greek-cyrillic/releases/download/NotoSans-v${PV}/NotoSans-v${PV}.zip;subdir=${BP}"
SRC_URI[sha256sum] = "0c34df072a3fa7efbb7cbf34950e1f971a4447cffe365d3a359e2d4089b958f5"

# Upright and italic, with wdth and wght axes.
NOTO_FONT_FILES = "NotoSans/googlefonts/variable-ttf/*.ttf"
