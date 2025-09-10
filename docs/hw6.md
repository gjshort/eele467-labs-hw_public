# Homework 6: Timed Counter

## Overview
In HW 6, I created a counter that will use an input clock source to increment a counter. Depending on the clock's frequency and the counter time desired, we count a certain number of clock cycles then set the 'done' output high for one clock cycle. 

The DE-10 Nano has a 50 MHz clock, so to create a 100 ns counter, we counted for 5 clock cycles. 10 clock cycles for a 200 ns timer.

I verified the behavior of the 100 and 200 ns timers under various operating conditions in a test bench.

## Deliverables
![HW6 Waveform & Transcript](assets/hw-6_waveform_&_transcript.png)
