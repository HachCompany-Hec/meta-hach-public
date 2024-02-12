SUMMARY = "Sandbox Test Module"
DESCRIPTION = "A friendly program that prints Hello World!"
LICENSE = "CLOSED"

inherit module

SRC_URI = "file://Makefile \
           file://sandbox.c \
          "
                    
S = "${WORKDIR}"

RPROVIDES:${PN} += "kernel-module-sandbox"
