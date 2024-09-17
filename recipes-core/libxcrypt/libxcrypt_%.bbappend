# Inheriting perlnative ensures that the build system uses the correct native tools and environment settings for Perl, 
# avoiding potential issues that might arise if it were to attempt to build Perl components using the target 
# (cross-compiled) environment.
inherit perlnative
