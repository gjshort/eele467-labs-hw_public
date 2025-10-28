# Lab 8: C LED Patterns

## Overview
In this lab, I wrote a C program to control the FPGA's LEDs from within Linux running on the SOC. This involved mapping the page of phyiscal memory that the base address of the FPGA Avalon Bus component, 'LED Patterns,' resides at to a page of virtual memory so that the program could write to the registers within the LED Patterns component. Hard-coding values to be written to the LEDs is boring, so we made the program more robust by accepting LED patterns and display times from the command line or from a file.  

## Deliverables
The led-patterns README can be found here: [README](../sw/led-patterns/README.md)

### Calculating the Memory Mapped Register Addresses 

The base address of the FPGA component is (as of now) 0xFF200000. To map a page of physical memory to virtual, we provide `mmap()` with the nearest page-aligned address, which is the address of our component, but with the "page sub-address" bits zeroed out: `base_addres & ~(PAGE_SIZE - 1)`. With the virtual page address received from `mmap()`, we can get the virtual address of our component by indexing into the virtual page by the "page sub-address": `offset = base_addr & (PAGE_SIZE - 1)`. Make sure to divide this by `sizeof(uint32_t*)` when adding it to the virtual page address to account for pointer arithmetic.

Now that we have the virtual address of the LED Patterns component, accessing the registers is easy. Since each register is 32 bits wide (this is for easy compatibility for our ARM-32 based system), we can simply add the associated register number to the virtual component address. For example to access the base_period register, register #1, we can add 1 to the virtual component address, and pointer arithmetic will automatically multiply this by `sizeof(uint32_t*)` to correctly point 32 bits ahead. Full details can be seen in `get_virtual_addr()`, `parse_file_args()`, and `loop_patterns()` inside led-patterns.c. 

