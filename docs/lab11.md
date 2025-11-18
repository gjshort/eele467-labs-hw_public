# Lab 11: Platform Device Driver

## Overview
In this lab, I wrote (copied) a platform device driver for the LED patterns component on the DE10 Nano. This allowed us to write to the device's registers through its character device file in `/dev` or through its attributes in `/sys/...` after exporting them to sysfs. We can now control the LEDs from kernel space and have created an interface to interact with our driver from userspace via system calls and file I/O. Now we can use languages such as bash and Python to write to our LEDs instead of writing an entire low-level C program for this simple application.

## Deliverables

### Questions

> What is the purpose of the platform bus?

The platform bus exists for devices that need to be interacted with from the driver level, but are not "discoverable" or "hot swappable" like USB and PCIe devices. I2C and SPI buses also exist and their devices are not discoverable, but these buses (and others) have dedicated subsystems separate from the platform bus.

> Why is the device driver's compatible property important?

The compatible property in the driver tells the OS what devices may be bound to it. The devices will also have a compatible property in their device tree node. If we want device X to be bound to driver Y, both compatible properties must contain at least one common device name between them.

> What is the probe function's purpose?

The probe function "sets up" the driver's relationship with its newly bound device. It will allocate kernel-space memory for the device and map the device's memory physical region into this virtual allocated space. Then, device memory can be read from/written to for initialization. Last, we store the device's private data in the platform device struct so that other functions can access it.

> How does your driver know what memory addresses are associated with your device?

In the device tree node we create for the device, the physical base address and range of addresses is defined in the node. When the kernel binds the device to our driver, this information is used during the allocation and mapping of the device's physical memory to the kernel virtual address space.

> What are the two ways we can write to our device's registers> In other words, what subsystems do we use to write to our registers?

We can either create a character device with the misc subsystem wrapper, which will allow us to write to the device's attributes we define in sysfs. By implementing `show()` and `store()` functions for our device, we can perform I/O on the registers through the read and write system calls. We can also write to the registers through the led_patterns file in `/dev`.

> What is the purpose of our struct led_patterns_dev state container?

The purpose of the state container is to hold the data for the specific device user the driver. This includes the pointers to the virtual addresses mapped to the device's registers so that we can perform I/O operations. The state container allows for multiple devices to use the same driver, but have a portable way to access the separated memory regions of each device.

