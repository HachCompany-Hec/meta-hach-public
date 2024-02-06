/*References: Linux Device Drivers, 3rd Edition
              https://stackoverflow.com/questions/44165208/no-such-device-or-address-linux-device-driver-development
              https://embetronicx.com/tutorials/linux/device-drivers/cdev-structure-and-file-operations-of-character-drivers/*/

#include <linux/module.h>    // included for all kernel modules
#include <linux/kernel.h>    // included for KERN_INFO
#include <linux/init.h>      // included for __init and __exit macros
#include <linux/types.h>     // included for dev_t
#include <linux/device.h>
#include <linux/kdev_t.h>
#include <linux/printk.h>
#include <linux/cdev.h>
#include <linux/fs.h>
#include <linux/err.h>

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Darshit Agrawal");
MODULE_DESCRIPTION("A Simple Hello World module");

static dev_t device_number;
static struct class *dev_class;
static struct device *my_device;
static struct cdev hello_cdev;

static int hello_open(struct inode *inode, struct file *file)
{
    printk(KERN_INFO "Hello: open\n");
    return 0;
}

static int hello_release(struct inode *inode, struct file *file)
{
    printk(KERN_INFO "Hello: release\n");
    return 0;
}

static ssize_t hello_read(struct file *filp, char *buffer, size_t length, loff_t *offset)
{
    printk(KERN_INFO "Hello World");
    return 0;
}

static struct file_operations fops = {
    .owner = THIS_MODULE,
    .read = hello_read,
    .open = hello_open,
    .release = hello_release
};

static int __init hello_init(void)
{
    alloc_chrdev_region(&device_number, 0, 1, "hello_module");
    printk(KERN_INFO "Hello world!\n");
    
    int major = MAJOR(device_number);
    int minor = MINOR(device_number);
    printk("MAJOR: %u, MINOR: %u", major, minor);
    
    cdev_init(&hello_cdev, &fops);

    hello_cdev.owner = THIS_MODULE;
    
    if((cdev_add(&hello_cdev, device_number, 1)) < 0)
    {
        pr_err("\nCannot add the device to the system");
        unregister_chrdev_region(device_number, 1);
    }

    dev_class = class_create(THIS_MODULE, "hello_class");
    if(IS_ERR(dev_class))
    {
        pr_err("\nCannot create the device");
        unregister_chrdev_region(device_number, 1);
        return -1;
    }
    
    my_device = device_create(dev_class, NULL, device_number, NULL, "hello_device");
    if(IS_ERR(my_device))
    {
        pr_err("\nFailed to create device");
        class_destroy(dev_class);
        unregister_chrdev_region(device_number, 1);
        return -1;
    }
    
    return 0;    // Non-zero return means that the module couldn't be loaded.
}

static void __exit hello_cleanup(void)
{
    device_destroy(dev_class, device_number);
    class_destroy(dev_class);
    cdev_del(&hello_cdev);
    unregister_chrdev_region(device_number, 1);
    printk(KERN_INFO "Cleaning up module.\n");
}

module_init(hello_init);
module_exit(hello_cleanup);
