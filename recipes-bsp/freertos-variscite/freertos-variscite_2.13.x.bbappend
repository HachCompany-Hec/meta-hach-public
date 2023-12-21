FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}/hach-common:"

# Custom compile function for imx8mp based SoM.
do_compile:${MACHINE}() {
    # Configure ARMGCC
    export ARMGCC_DIR="${STAGING_DIR_NATIVE}${bindir}/cortexm-toolchain-cross-${CM_GCC}"

    # Build all board in CM_BOARD
    for cm_board in ${CM_BOARD}; do
        # Determine if demos should be compiled from recipe list or all demos in source repo
        if "${@bb.utils.contains('PACKAGECONFIG_CONFARGS', '--with-all-demos', 'true', 'false', d)}"; then
            DEMO_LIST=$(find ${S}/boards/${cm_board} -type d -name "armgcc" -printf "%P/\n" | sed 's|/armgcc/|/|')
        else
            DEMO_LIST="${CM_DEMOS}"
        fi

        # Build all demos in CM_DEMOS
        for CM_DEMO in ${DEMO_LIST}; do
            compile_fw "${S}/boards/${cm_board}/${CM_DEMO}/armgcc"
        done
    done
}

# Custom Install function for imx8mp based SoM.
do_install:${MACHINE}() {
    if "${@bb.utils.contains('PACKAGECONFIG_CONFARGS', '--with-rproc-scripts', 'true', 'false', d)}"; then
        # Install scripts
        install -d ${D}${sysconfdir}/remoteproc
        install -m 0755 ${WORKDIR}/variscite-rproc-u-boot ${D}${sysconfdir}/remoteproc
        install -m 0755 ${WORKDIR}/variscite-rproc-linux ${D}${sysconfdir}/remoteproc
        install -m 0644 ${WORKDIR}/variscite-rproc-common.sh ${D}${sysconfdir}/remoteproc
        install -m 0644 ${WORKDIR}/variscite-rproc.conf ${D}${sysconfdir}/remoteproc
    fi

    # Install firmware
    install -d ${D}${nonarch_base_libdir}/firmware/
    install -d ${D}/boot/

    # Install all demos for each board
    for cm_board in ${CM_BOARD}; do

        case "$cm_board" in
        dart_mx8mp) :
            CM_FW_SUFFIX="dart"
        ;;
        som_mx8mp) :
            CM_FW_SUFFIX="som"
        ;;
        *) :
            CM_FW_SUFFIX=""
        ;;
        esac

        # Determine if demos should be installed from recipe list or all demos in source repo
        if "${@bb.utils.contains('PACKAGECONFIG_CONFARGS', '--with-all-demos', 'true', 'false', d)}"; then
            DEMO_LIST=$(find ${S}/boards/${cm_board} -type d -name "armgcc" -printf "%P/\n" | sed 's|/armgcc/|/|')
        else
            DEMO_LIST="${CM_DEMOS}"
        fi

        # Install all demos in CM_DEMOS
        for CM_DEMO in ${DEMO_LIST}; do
            DIR_GCC="${S}/boards/${cm_board}/${CM_DEMO}/armgcc"
            # Install all build targets
            for CM_BUILD_TARGET in ${CM_BUILD_TARGETS}; do
                TARGET_DIR="${DIR_GCC}/${CM_BUILD_TARGET}"

                # If target does not exist, skip it as some examples may be missing specific targets
                if [ ! -d ${TARGET_DIR} ]; then
                    continue
                fi

                # Install elf
                FILE_CM_FW="$(basename ${TARGET_DIR}/*.elf)"
                install -m 644 ${TARGET_DIR}/${FILE_CM_FW} ${D}${nonarch_base_libdir}/firmware/cm_${FILE_CM_FW}.${CM_BUILD_TARGET}_${CM_FW_SUFFIX}

                # Install bin
                FILE_CM_FW="$(basename ${TARGET_DIR}/*.bin)"
                install -m 644 ${TARGET_DIR}/${FILE_CM_FW} ${D}/boot/cm_${FILE_CM_FW}.${CM_BUILD_TARGET}_${CM_FW_SUFFIX}
            done
        done
    done
}

# Append HACH MACHINE names.
COMPATIBLE_MACHINE = "(mx9-nxp-bsp|imx8mm-var-dart|imx8mn-var-som|imx8mp-var-dart|imx8mq-var-dart|r2101|r2102|r2103|r9861)"
