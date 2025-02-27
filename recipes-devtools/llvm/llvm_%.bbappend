# Fix a bug with sstate pack/unpack handling. sstate.bbclass removes certain paths and replaces them woth FIXME...
# tokens using sed, but for reasons not currently clear does not completely undo that operation when unpacking. Newer 
# upstream llvm recipes unintentionally work around that with the following prepend, which is also needed to ensure 
# build paths don't leak in to llvm's config anyway.

# TODO: remove this when we have newer llvm recipes than Variscite's Scarthgap repo.

do_compile:prepend:class-nativesdk() {
        sed -i -e "s,${WORKDIR},,g" ${B}/tools/llvm-config/BuildVariables.inc
}
