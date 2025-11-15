/*-------------------------------------------
* 
* EELE 467: Lab 11 - Platform Device Driver
*
* Griffin Short
*
*------------------------------------------*/

#include <linux/module.h> 		// Kernel module definitions
#include <linux/platform_device.h> 	// Platform device/driver definitions
#include <linux/mod_devicetable.h> 	// of_device_id, MODULE_DEVICE_TABLE

/**
* led_patterns_probe() - Initialize device when a match is found
* @pdev: Platform device structure associated with our led patterns device;
* pdev is automatically created by the driver core based upon our
* led patterns device tree node.
*
* When a device that is compatible with this led patterns driver is found, the
* driver's probe function is called. This probe function gets called by the
* kernel when an led_patterns device is found in the device tree.
*/
static int led_patterns_probe(struct platform_device *pdev)
{
	pr_info("led_patterns_probe\n");
	return 0;
}

/**
* led_patterns_probe() - Remove an led patterns device.
* @pdev: Platform device structure associated with our led patterns device.
*
* This function is called when an led patterns devicee is removed or
* the driver is removed.
*/
static int led_patterns_remove(struct platform_device *pdev)
{
	pr_info("led_patterns_remove\n");
	return 0;
}
