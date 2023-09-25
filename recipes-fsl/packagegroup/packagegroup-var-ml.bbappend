# Remove this recipe since it is breaking the build with sub recipe build called "onnxruntime" from Microsoft.
ML_PKGS:remove:mx8mp-nxp-bsp = "deepview-rt"
ML_PKGS:remove:mx8-nxp-bsp = "onnxruntime"

#
# MX9 - Do review packagegroup-var-ml.bb main recipe for Machine MX9 Do also review these packages BB recipes to make
#       sure that these recipes do not include RDEPENDS each other. In this case deepview-rt includes onnxruntime recipe
#       so if you only remove onnxruntime then also it will be compiled and build will fail since onnxruntime recipe
#       manipulates ".gitignore" file during compile time. Not sure why Microsoft did this recipe this way. Yocto must
#       not manipulates any files outside of Yocto build system unless it is explicitly designed to do so in our recipes.
#
ML_PKGS:remove:mx9-nxp-bsp = " \
    deepview-rt \
    deepview-rt-examples \
    onnxruntime \
    onnxruntime-native \
    onnxruntime-tests \
"
