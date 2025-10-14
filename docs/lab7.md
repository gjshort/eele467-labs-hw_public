# Lab 7: System Console and devmem

## Overview
In this lab, I first used the Quartus System Console to verify the Lightweight Bus connection to the memory-mapped registers in my FPGA design. Once I could successfully read and write, I then moved to our real use case: control via Linux. Writing devmem.c involved mapping the physical address of the registers to a virtual address within Linux and then reading/writing from/to that virtual address.

## Deliverables

> What hex value did you write to base_period to have a 0.125 second base period?

The base_period register is stuctured as a fixed point number [u8.7] and ignores the upper 24 bits of the bus, I needed to write 0b00010000 = 0x10 to achieve base period of 0.125, or 1/8, seconds.

> What hex value did you write to base_period to have a 0.5625 second base period?

0.5625 = 0.5 + 0.0625 = (1/2) + (1/16). This corresponds to 0b01001000 = 0x48 in the base_period register.

> In your own words, summarize the devmem.c program given in this lab.

devmem.c maps the physical address of our memory-mapped registers to a virtual address within Linux in order to perform read and write operations from Linux. We start by finding the closest page-aligned address to the physical register address. This is passed to mmap() so that we can obtain a virtual address for the start of a page. Then, we calculate the offset of our target register within the page using the page sub-address bits in our physical address. Adding this offset to the virtual page address gives us the full virtual address of the register. We are now able to read/write from/to the virtual address of the register, which will then be reflected at the physical address through the page table translations.

> What was the most confusing part of devmem.c? 

Mainly understanding the page alignment mask/process. It makes clear sense now, but it was a bit tricky to think about until I saw the page offset get added back into the virtual address.
