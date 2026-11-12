# Common settings for the Google Noto Sans font recipes. A recipe sets SRC_URI, its checksums, LIC_FILES_CHKSUM and NOTO_FONT_FILES (paths relative to ${S}; shell globs are allowed).
HOMEPAGE ?= "https://notofonts.github.io"
SECTION = "fonts"
LICENSE = "OFL-1.1"

# Fonts need no compiler or C library.
INHIBIT_DEFAULT_DEPS = "1"

inherit allarch fontcache

do_configure[noexec] = "1"
do_compile[noexec] = "1"

# Each recipe gets its own font directory, named after the recipe with 'noto-sans-variable' shortened to 'noto-sans'.
# Listing the directory in FILES avoids globbing variable font file names, whose '[' and ']' FILES would treat as
# character classes.
NOTO_FONT_DIR ?= "${datadir}/fonts/truetype/${@d.getVar('BPN').replace('noto-sans-variable', 'noto-sans', 1)}"

do_install() {
    install -d ${D}${NOTO_FONT_DIR}
    for f in ${NOTO_FONT_FILES}; do
        install -m 0644 ${S}/$f ${D}${NOTO_FONT_DIR}/
    done
}

FILES:${PN} = "${NOTO_FONT_DIR}"
