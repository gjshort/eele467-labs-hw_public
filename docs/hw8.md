# Homework 8: Asynchronous Conditioner

## Overview
In this homework, I created a VHDL component to condition asynchronous inputs. The first sub-component, the synchronizer, synchronized the input signal and was written previously. The synchronized input was then fed into another sub-component, the debouncer, which eliminated fluctuations in the input signal within a certain window. This smoothed version of the original input was then sent into the one_pulse sub-component which outputs a single clock-cycle-wide pulse per rising edge of its input. The async_conditioner wraps these subcomponents into one signal processor with an asynchronous input and a synchronous output.

## Deliverables

Testbench outputs per component

### Debouncer

![HW8 Debouncer Waveform & Transcript](assets/hw-8_debouncer_sim.png)

### One_Pulse

![HW8 One_Pulse Waveform & Transcript](assets/hw-8_one_pulse_sim.png)

### Async_conditioner

![HW8 Async_conditioner Waveform & Transcript](assets/hw-8_async_conditioner_sim.png)
