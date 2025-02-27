SUMMARY = "Hach Image with ONLY OSS (Open Source Software)."
DESCRIPTION = "Hach Image with ONLY OSS (Open Source Software)."

require hach-common.inc

IMAGE_POSTPROCESS_COMMAND += "fix_filename"

fix_filename(){
    ln -f -s ${DEPLOY_DIR_IMAGE}/${PN}-${PROJECT}.rootfs.tar.zst ${DEPLOY_DIR_IMAGE}/${PN}-${MACHINE}.rootfs.tar.zst
}

# Monkey patch in our own version of sdk.populate to allow shipping libGL. This is just a copy of the real
# thing from poky/meta/lib/oe/sdk.py but with the lines removing libGL commented out. We need to ship libGL
# so the SDK can run QEMU with graphics enabled.

fakeroot python do_populate_sdk:prepend() {
    def hach_populate(self):
        bb.warn("Using the Hach override of sdk.populate")

        self.mkdirhier(self.sdk_output)

        # call backend dependent implementation
        self._populate()

        # Don't ship any libGL in the SDK
        #self.remove(os.path.join(self.sdk_output, self.sdk_native_path,
        #                 self.d.getVar('libdir_nativesdk').strip('/'),
        #                 "libGL*"))

        # Fix or remove broken .la files
        self.remove(os.path.join(self.sdk_output, self.sdk_native_path,
                                 self.d.getVar('libdir_nativesdk').strip('/'),
                                 "*.la"))

        # Link the ld.so.cache file into the hosts filesystem
        link_name = os.path.join(self.sdk_output, self.sdk_native_path,
                                 self.sysconfdir, "ld.so.cache")
        self.mkdirhier(os.path.dirname(link_name))
        os.symlink("/etc/ld.so.cache", link_name)

        execute_pre_post_process(self.d, self.d.getVar('SDK_POSTPROCESS_COMMAND'))

    import oe.sdk
    from oe.utils import execute_pre_post_process

    oe.sdk.Sdk.populate = hach_populate
}
