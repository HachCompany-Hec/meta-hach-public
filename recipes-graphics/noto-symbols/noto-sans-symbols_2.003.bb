# Noto Sans Symbols is not provided by meta-noto, so build it from upstream using meta-noto's classes.
inherit noto-fonts-hinted
inherit noto-styles

STYLE_EDGE = "Sans"
STYLE_LANG = "Symbols"

LIC_FILES_CHKSUM = "file://OFL.txt;md5=dc4831ae01aceada1ebe8f4917cdbc1b"
SRC_URI[sha256sum] = "0c113cdcf6c31d050b80dac39fba2d804a6985281012e76e9220c0a00da007f3"
