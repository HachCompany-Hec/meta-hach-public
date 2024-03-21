//-----------------------------------------------------------------------------
//! @file sandbox.c
//
//! @brief This file contains the implementation of the sandbox module.
//
//! This module is a simple example of a kernel module, which creates a new
//! character device and provides a simple read interface. Reading from the
//! device will return a fixed message.
//
//-----------------------------------------------------------------------------

#include <linux/module.h>
#include <linux/fs.h>
#include <linux/cdev.h>
#include <linux/device.h>
#include <linux/uaccess.h>

// The name of the device file that will be created
#define DEVICE_NAME "sandbox"

// The message that will be returned when reading from the device
#define MESSAGE "Hello from the sandbox module!\n"

// static variables for the device number, cdev, and class
static dev_t dev;
static struct cdev cdev;
static struct class *cl;

//-----------------------------------------------------------------------------
//! function: sandbox_open
//!
//! This function is called when the device file is opened.
//!
//! @param[in] inode - pointer to the inode structure
//! @param[in] file - pointer to the file structure
//!
//! @return 0 on success, or an error code on failure
//-----------------------------------------------------------------------------
static int sandbox_open(struct inode *inode, struct file *file)
{
	pr_info("sandbox: open()\n");
	return 0;
}

//-----------------------------------------------------------------------------
//! function: sandbox_release
//!
//! This function is called when the device file is closed.
//!
//! @param[in] inode - pointer to the inode structure
//! @param[in] file - pointer to the file structure
//!
//! @return 0 on success, or an error code on failure
//-----------------------------------------------------------------------------
static int sandbox_release(struct inode *inode, struct file *file)
{
	pr_info("sandbox: release()\n");
	return 0;
}

//-----------------------------------------------------------------------------
//! function: sandbox_read
//!
//! This function is called when the device file is read from.
//!
//! @param[in] file - pointer to the file structure
//! @param[out] buf - pointer to the user buffer
//! @param[in] count - number of bytes to read
//! @param[in,out] ppos - pointer to the file position
//!
//! @return the number of bytes read, or an error code on failure
//-----------------------------------------------------------------------------
static ssize_t sandbox_read(struct file *file, char __user *buf, size_t count, loff_t *ppos)
{
	pr_info("sandbox: read()\n");
	return simple_read_from_buffer(buf, count, ppos, MESSAGE, strlen(MESSAGE));
}

//-----------------------------------------------------------------------------
//! file operations structure for the device
//-----------------------------------------------------------------------------
static const struct file_operations fops = {
	.owner = THIS_MODULE,
	.open = sandbox_open,
	.release = sandbox_release,
	.read = sandbox_read,
};

//-----------------------------------------------------------------------------
//! function: sandbox_init
//!
//! This function is called when the module is loaded.
//!
//! @return 0 on success, or an error code on failure
//-----------------------------------------------------------------------------
static int __init sandbox_init(void)
{
	int ret;

	ret = alloc_chrdev_region(&dev, 0, 1, DEVICE_NAME);
	if (ret < 0) {
		pr_err("sandbox: alloc_chrdev_region() failed\n");
		return ret;
	}

	cdev_init(&cdev, &fops);
	ret = cdev_add(&cdev, dev, 1);
	if (ret < 0) {
		pr_err("sandbox: cdev_add() failed\n");
		goto cdev_add_failed;
	}

	cl = class_create(THIS_MODULE, DEVICE_NAME);
	if (IS_ERR(cl)) {
		pr_err("sandbox: class_create() failed\n");
		ret = PTR_ERR(cl);
		goto class_create_failed;
	}

	device_create(cl, NULL, dev, NULL, DEVICE_NAME);

	pr_info("sandbox: module loaded\n");
	return 0;

class_create_failed:
	cdev_del(&cdev);
cdev_add_failed:
	unregister_chrdev_region(dev, 1);
	return ret;
}

//-----------------------------------------------------------------------------
//! function: sandbox_exit
//!
//! This function is called when the module is unloaded.
//-----------------------------------------------------------------------------
static void __exit sandbox_exit(void)
{
	device_destroy(cl, dev);
	class_destroy(cl);
	cdev_del(&cdev);
	unregister_chrdev_region(dev, 1);
	pr_info("sandbox: module unloaded\n");
}

//-----------------------------------------------------------------------------
//! module initialization
//-----------------------------------------------------------------------------
module_init(sandbox_init);

//-----------------------------------------------------------------------------
//! module exit
//-----------------------------------------------------------------------------
module_exit(sandbox_exit);

//-----------------------------------------------------------------------------
//! module information
//-----------------------------------------------------------------------------
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("A simple kernel module for testing");
MODULE_VERSION("0.1");
