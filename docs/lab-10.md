# Lab 10: Device Trees

## Overview
In this lab, I set up the device tree structure for my LED patterns component by creating a new empty device tree source file that includes the DE10 Nano's dts file, which is just a duplicate of the DE0 Nano's dts file with modified model and compatible fields. Inside the DE10's dts file, I changed the 'leds' node to specify that the SoC's onboard user LED is a green LED and its function is to act as a heartbeat. Additionally, I set the default behavior of the LED to be a heartbeat within 'menuconfig.' Now, I can directly control the onboard user LED through the `echo` command within the LED's sysfs directory.


## Deliverables

> What is the purpose of a device tree?

The purpose of a device tree is to inform the OS about hardware connected to the system at run-time instead of having to explicitly do it at boot. It allows us to easily perform I/O operations on external hardware by defining the specifics of the hardware, its registers, behaviors, etc. in a clean data structure.
