#!/bin/sh
# Runs as PID 1 in place of /sbin/init (the real init is moved to /sbin/init.orig). Mounts a
# tmpfs-backed overlay over the read-only rootfs, pivots into it, then hands over to the real init.
# Writes anywhere in / land in RAM and are discarded on reboot. The untouched rootfs stays
# available, read-only, at /rofs.
#
# If anything fails before the pivot, the overlay is torn down and the system boots as a plain
# read-only rootfs instead.

PATH=/usr/sbin:/usr/bin:/sbin:/bin
REAL_INIT=/sbin/init.orig
TMPFS_SIZE="@TMPFS_SIZE@"

log() {
    echo "hec-preinit: $*" > /dev/console 2>&1
}

setup_overlay() {
    mount -t proc proc /proc || return 1
    mount -t tmpfs -o "size=$TMPFS_SIZE,mode=0755" tmpfs /mnt || return 1
    mkdir /mnt/upper /mnt/work /mnt/newroot || return 1

    mount -t overlay overlay \
        -o "lowerdir=/,upperdir=/mnt/upper,workdir=/mnt/work" /mnt/newroot || return 1

    mkdir -p /mnt/newroot/rofs || return 1

    cd /mnt/newroot || return 1
    pivot_root . rofs || return 1
    cd /

    # On the new root there is no going back, so carry on to init regardless.
    mount --move /rofs/dev /dev || log "failed to move /dev"
    mount --move /rofs/proc /proc || log "failed to move /proc"
    return 0
}

if ! setup_overlay; then
    log "failed to set up the root overlay, booting read-only"
    cd /
    umount /mnt/newroot 2> /dev/null
    umount /mnt 2> /dev/null
    umount /proc 2> /dev/null
fi

exec $REAL_INIT "$@"
