# Lab 7: System Console and devmem

## Overview


## Deliverables

> What hex value did you write to base_period to have a 0.125 second base period?

The base_period register is stuctured as a fixed point number [u8.7] and ignores the upper 24 bits of the bus, I needed to write 0b00010000 = 0x10 to achieve base period of 0.125, or 1/8, seconds.
