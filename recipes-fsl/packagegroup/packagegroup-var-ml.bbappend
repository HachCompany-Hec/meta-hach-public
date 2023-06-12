# Remove this recipe since it is breaking the build with sub recipe build called "onnxruntime" from Microsoft.
ML_PKGS:remove:mx8mp-nxp-bsp = "deepview-rt"
ML_PKGS:remove:mx8-nxp-bsp = "onnxruntime"
