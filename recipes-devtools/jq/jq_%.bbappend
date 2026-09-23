FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# HEC-3942 (wrynose BSP upgrade): fix an infinite-loop regression in delpaths_sorted() that was
# accidentally introduced by the CVE-2026-47770 security patch (a missing "j++" turns the inner
# while loop into an infinite spin whenever del()/delpaths() groups two or more sibling paths).
# See the patch header for full details.
SRC_URI += "file://0001-fix-delpaths_sorted-infinite-loop-regression.patch"
