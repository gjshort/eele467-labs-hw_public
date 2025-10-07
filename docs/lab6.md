# Lab 6: Platform Designer

## Overview
In this lab I got my LED Patterns component ready to be interfaced with by the SoC's onboard ARM processor. This involved creating a new component that wrapped the LED Patterns component and included the necessary signals/logic to communicate with the ARM processor via the Avalon Bus Interface on the SoC's Lightweight Bus. 

### System Architecture
These are directly wired to the LED Patterns component as they drive the operation of the component. The switches, push_button, and led signals are still directly connected to the LED Patterns component from the top-level file since the ARM processor does not have control over them and can be excluded from the Avalon bus logic.

![Avalon_Sys_Arch](assets/lab06_system_arch_diagram_img.png)



### Register Map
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


## Deliverables


