KERNEL_SRC := /opt/hachdev/sdk/hec/r2102/sysroots/armv8a-poky-linux/usr/src/kernel

obj-m += hello.o

SRC := $(shell pwd)

all:
	make -C /opt/hachdev/sdk/hec/r2102/sysroots/armv8a-poky-linux/usr/src/kernel M=$(SRC)

modules_install:
	make -C /opt/hachdev/sdk/hec/r2102/sysroots/armv8a-poky-linux/usr/src/kernel M=$(SRC) modules_install
	

clean:
	rm -f *.o *~ core .depend .*.cmd *.ko *.mod.c
	rm -f Module.markers Module.symvers modules.order
	rm -rf .tmp_versions Modules.symvers
