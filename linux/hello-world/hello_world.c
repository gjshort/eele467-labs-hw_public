/*--------------------------------------------
*
* EELE 467: HW 11 - Hello World Kernel Module
*
*
*-------------------------------------------*/

#include <linux/module.h>
#include <linux/init.h>
#include <linux/kernel.h>

static int __init hello(void)
{
	printk(KERN_INFO "Hello World\n");
	return 0;
}

static void __exit goodbye(void)
{
	printk(KERN_INFO "Goodbye, curel world\n");
}

// Register init and exit functions with kernel
module_init(hello);
module_exit(goodbye);

// Metadata
MODULE_AUTHOR("Griffin Short");
MODULE_LICENSE("GPL");
