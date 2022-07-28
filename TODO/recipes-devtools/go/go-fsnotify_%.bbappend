# Setting correct latest Dunfell Branch meta-virtulization later. UPSTREAM repo commit has change to fix "go-fsnotify"
# GIT Fetch issue.
#   For more detail visit commit webpage,
#       https://git.yoctoproject.org/meta-virtualization/commit/?h=dunfell&id=c4f156fa93b37b2428e09ae22dbd7f5875606f4d
#       https://git.yoctoproject.org/meta-virtualization/log/?h=dunfell
SRC_URI = "git://${PKG_NAME}.git;branch=main;protocol=https"
