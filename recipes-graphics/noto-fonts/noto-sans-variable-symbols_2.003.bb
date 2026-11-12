require noto-sans.inc

SUMMARY = "Google Noto Sans Symbols and Symbols 2 fonts"
DESCRIPTION = "Noto Sans Symbols variable font, plus Noto Sans Symbols 2 for arrows, shapes, braille and other symbols \
it does not cover. Upstream only releases Symbols 2 as a single static weight."
HOMEPAGE = "https://github.com/notofonts/symbols"
LIC_FILES_CHKSUM = " \
    file://symbols/OFL.txt;md5=dc4831ae01aceada1ebe8f4917cdbc1b \
    file://symbols2/OFL.txt;md5=dc4831ae01aceada1ebe8f4917cdbc1b \
"

# PV is the Symbols version; Symbols 2 is released separately with its own version.
SYMBOLS2_PV = "2.008"

NOTOFONTS_SYMBOLS = "https://github.com/notofonts/symbols/releases/download"

# Both release zips have OFL.txt at their root, so each is unpacked into its own subdirectory of ${S}.
SRC_URI = " \
    ${NOTOFONTS_SYMBOLS}/NotoSansSymbols-v${PV}/NotoSansSymbols-v${PV}.zip;name=symbols;subdir=${BP}/symbols \
    ${NOTOFONTS_SYMBOLS}/NotoSansSymbols2-v${SYMBOLS2_PV}/NotoSansSymbols2-v${SYMBOLS2_PV}.zip;name=symbols2;subdir=${BP}/symbols2 \
"
SRC_URI[symbols.sha256sum] = "0c113cdcf6c31d050b80dac39fba2d804a6985281012e76e9220c0a00da007f3"
SRC_URI[symbols2.sha256sum] = "346c930bbe8eb946701a05c54e9c11a2094dee1d93c387bf1771c0a3e335688f"

NOTO_FONT_FILES = " \
    symbols/NotoSansSymbols/googlefonts/variable-ttf/*.ttf \
    symbols2/NotoSansSymbols2/googlefonts/ttf/NotoSansSymbols2-Regular.ttf \
"
