# Lab 6: Platform Designer

## Overview
In this lab I got my LED Patterns component ready to be interfaced with by the SoC's onboard ARM processor. This involved creating a new component that wrapped the LED Patterns component and included the necessary signals/logic to communicate with the ARM processor via the Avalon Bus Interface on the SoC's Lightweight Bus. 

## System Architecture
The memory mapped registers that are able to be written to by the ARM processor are directly wired to the LED Patterns component as they drive the operation of the component. The switches, push_button, and led signals are still directly connected to the LED Patterns component from the top-level file since the ARM processor does not have control over them and can be excluded from the Avalon bus logic. All Avalon bus signals are handled within separate read and write processes. These processes control the memory mapped register I/O operations that drive the communication between the FPGA and ARM CPU.

![Avalon_Sys_Arch](assets/lab06_system_arch_diagram_img.png)


## Register Map
The implemented memory mapped registers that are able to be interfaced with by the ARM processor are 

#### HPS_LED_CONTROL_MMR
![HPS_MMR_MAP](assets/lab06_hps_mmr_bitmap.png)


#### BASE_PERIOD_MMR
![BASE_PER_MAP](assets/lab06_baseperiod_mmr_bitmap.png)


#### LED_REG_MMR 
![LED_REG_MAP](assets/lab06_led_mmr_bitmap.png)


To write to the registers, the 'avs_write' signal must be pulled high and 'avs_address' set to the correct register address by the ARM processor. Upon these conditions, the contents of the 'avs_writedata' bus will be stored in the register specified by 'avs_address'. Invalid addresses will result in no registers being written to. 

To read from the MMRs, the 'avs_read' signal must be pulled high and 'avs_address' set to the correct register address by the ARM processor. The contents of the specified register will be written to 'avs_readdata'. Invalid addresses will default to writing zeros to the bus.

#### Address Map
| Register | Address |
| :----:   | :----:  |
| HPS_LED_CONTROL_MMR | 00 |
| BASE_PERIOD_MMR | 01 |
| LED_REG_MMR | 10 |


## Platform Designer
 
> How did you connect these registers to the ARM CPUs in the HPS?

To connect my memory mapped registers to the HPS, I created the appropriate Avalon Bus I/O signals that Platform Designer could recognize. These signals are then routed to the Avalon Bus, but they didn't do anything inside my component at first. I had to write avalon_reg_read and avalon_reg_write processes inside my component to handle the Avalon Bus logic.

> What is the base address of your component in your Platform Designer system?

The Avalon bus base address of my LED_Patterns_Avalon component is 0x00000000 since it is the only component on the Avalon bus. Therefore, the physical base address is 0xFF200000 as this is the base physical address of the Avalon bus memory space.
