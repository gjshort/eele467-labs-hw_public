# Lab 11: Platform Device Driver

## Overview


## Deliverables

### Questions

> What is the purpose of the platform bus?

The platform bus exists for devices that need to be interacted with from the driver level, but are not "discoverable" or "hot swappable" like USB and PCIe devices. I2C and SPI buses also exist and their devices are not discoverable, but these buses (and others) have dedicated subsystems separate from the platform bus.

> Why is the device driver's compatible property important?

The compatible property in the driver tells the OS what devices may be bound to it. The devices will also have a compatible property in their device tree node. If we want device X to be bound to driver Y, both compatible properties must contain at least one common device name between them.

> What is the probe function's purpose?

The probe function "sets up" the driver's relationship with its newly bound device. It will allocate kernel-space memory for the device and map the device's memory physical region into this virtual allocated space. Then, device memory can be read from/written to for initialization. Last, we store the device's private data in the platform device struct so that other functions can access it.

> How does your driver know what memory addresses are associated with your device?

In the probe function, when we allocate kernel memory, we pass the size of the device state container to `devm_kzalloc()`. So we now have a chunk of memory big enough to address the device's memory space. Then, when we remap the device's memory into virtual addresses, we pass the platform_device struct to `devm_platform_ioremap_resource()`. Now, we have a pointer to the top of the device's remapped virtual address space that can be indexed into in order to read/write the device's memory and/or registers. Setting the state container pointers to these specific offsets, we can perform I/O for the life cycle of the driver-device relationship without recalculating, reallocating, or remapping the memory space of our device.

> What are the two ways we can write to our device's registers> In other words, what subsystems do we use to write to our registers?

We can either create a character device with the misc subsystem wrapper, which will allow us to define the functionality of the system calls that we choose to have available for our device (read, write, open, close, etc.). By implementing `show()` and `store()` functions for our device, we can perform I/O on the registers through the read and write system calls. These are hidden beneath typical bash commands such as `echo` and `cat`.

The simpler, but less useful method is to just write to the registers inside the probe function where we are just utilizing raw platform device functionality.

> What is the purpose of our struct led_patterns_dev state container?

The purpose of the state container is to hold the data for the specific device user the driver. This includes the pointers to the virtual addresses mapped to the device's registers so that we can perform I/O operations. The state container allows for multiple devices to use the same driver, but have a portable way to access the separated memory regions of each device.




