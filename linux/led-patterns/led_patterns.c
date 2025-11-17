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
#include <linux/io.h>			// iowrite32/ioread32

/**
* struct led_patterns_dev - Private led patterns device struct.
* @base_addr: Pointer to the component's base address
* @hps_led_control: Address of the hps_led_control register
* @base_period: Address of the base_period register
* @led_reg: Address of the led_reg register
*
* An led_patterns_dev struct gets created for each led patterns component.
*/
struct led_patterns_dev {
	void __iomem *base_addr;
	void __iomem *hps_led_control;
	void __iomem *base_period;
	void __iomem *led_reg;
};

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
static void led_patterns_remove(struct platform_device *pdev)
{
	pr_info("led_patterns_remove\n");
	return;
}

/*
* Define the compatible property used for matching devices to this driver,
* then add our device id structure to the kernel's device table. For a device
* to be matched with this driver, its device tree node must use the same
* compatible string as defined here.
*/
static const struct of_device_id led_patterns_of_match[] = {
	{ .compatible = "Short,led_patterns", },
	{ }
};
MODULE_DEVICE_TABLE(of, led_patterns_of_match);


/*
* struct led_patterns_driver - Platform driver struct for the led_patterns driver
* @probe: Function that's called when a device is found
* @remove: Function that's called when a device is removed
* @driver.owner: Which module owns this driver
* @driver.name: Name of the led_patterns driver
* @driver.of_match_table: Device tree match table
*/
static struct platform_driver led_patterns_driver = {
	.probe  = led_patterns_probe,
	.remove = led_patterns_remove,
	.driver = {
		.owner = THIS_MODULE,
		.name  = "led_patterns",
		.of_match_table = led_patterns_of_match,
	},
};


module_platform_driver(led_patterns_driver);

MODULE_LICENSE("Dual MIT/GPL");
MODULE_AUTHOR("Griffin Short");
MODULE_DESCRIPTION("led_patterns driver");



