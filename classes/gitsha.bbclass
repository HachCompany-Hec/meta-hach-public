#
# gitsha.bbclass: Logs the git SHA of the current source for recipes inheriting this class.
#
# Hach Company 2025
#

# Add a task which logs the git commit hash of the project's source code.
addtask do_fetchlog after do_unpack before do_patch
python do_fetchlog() {
    proj = d.getVar('PN')
    source_dir = d.getVar('S')

    # Determine git commit hash
    commit_hash = None
    try:
        import subprocess

        result = subprocess.run(["git", "-C", source_dir, "rev-parse", "HEAD"], capture_output=True, text=True)
        commit_hash = result.stdout.strip()

        # Log the project's git hash
        bb.note("GIT_SHA[%s]=%s" % (proj, commit_hash))
    except:
        bb.warn("Unable to determine git commit SHA for %s" % proj)

    # Log the git SHA of the source into a temporary file
    if commit_hash is not None:
        try:
            # Write the commit hash to a temp file
            sha_file = d.getVar('WORKDIR') + '/GIT_SHA'
            with open(sha_file, 'w') as f:
                f.write(commit_hash)
        except:
            bb.warn("Unable to write git commit SHA for %s" % proj)
}

do_install:append() {
    install -d ${D}${sysconfdir}/gitsha
    cat ${WORKDIR}/GIT_SHA > ${D}${sysconfdir}/gitsha/${PN}
    echo >> ${D}${sysconfdir}/gitsha/${PN}
    #bbplain "Installed git SHA $(cat ${WORKDIR}/GIT_SHA)"
}

# Save the git SHA on the file system in /etc/gitsha/<recipe_name>
FILES:${PN} += "\
    ${sysconfdir}/gitsha/${PN} \
"
