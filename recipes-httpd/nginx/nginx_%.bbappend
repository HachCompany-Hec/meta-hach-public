# HEC-3942 (wrynose BSP upgrade): GCC 15 adds -Werror=unterminated-string-initialization, which
# fires on nginx's bundled njs (JavaScript engine) sources initializing fixed-size u_char arrays
# with a string literal exactly the array's length (e.g. `hex[16] = "0123456789ABCDEF"`), losing
# only the implicit NUL terminator that njs never relies on. This is upstream njs source, not code
# we own, so just relax this one warning to a non-fatal warning instead of patching every call site.
CFLAGS:append = " -Wno-error=unterminated-string-initialization"

# The split debug-info package for nginx embeds an absolute TMPDIR path in the DWARF debug data
# (unrelated to any wrynose-specific change); this is debug-only metadata, not shipped in the
# stripped runtime binary, so skip the QA check rather than fighting the debuginfo pathing.
INSANE_SKIP:${PN}-dbg += "buildpaths"
