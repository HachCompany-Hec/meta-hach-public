# oe-core's PACKAGECONFIG[readline] passes --with-readline-header=${includedir}/...
# which resolves to the target path (/usr/include), not the recipe-sysroot path
# used during cross-compilation. sqlite3's build script turns that into a
# literal "-I/usr/include", which GCC's poison-system-directories check now
# rejects as a hard error (previously only a warning). Override to use the
# actual staging sysroot include dir.
PACKAGECONFIG[readline] = "--enable-readline --with-readline-header=${STAGING_INCDIR}/readline/readline.h,--disable-readline,readline ncurses"
