# Lab 4 - LED Patterns
## Project Overview
In this lab, I created a VHDL component that could display various patterns on the LEDs on the DE10-Nano board. This mainly consisted of a finite state machine to handle the user input and passively running LED patterns (more in the System Architecture section).
### Functional Requirements
#### HW/SW Control Switch
The hps_led_control signal is used to switch between hardware and software control of the LEDs. If hps_led_control is true, led_reg needs to be displayed on the LEDs. If hps_led_control is false, the LEDs show the LED patterns output by the LED pattern state machine.

#### State Machine
1. led[7] always blinks at 1×base_period seconds regardless of what the state machine is doing.
2. The state machine needs to have states for the 5 LED patterns described below.     
    - Pattern 0: **led[6:0]** show one lit LED shifting right at 1/2 ∗ base_period seconds (circular right shifting). This is the default reset/power-up state. 
    - Pattern 1: **led[6:0]** show two lit LEDs side-by-side, shifting left at 1/4 ∗ base_period seconds (circular left shifting).
    - Pattern 2: **led[6:0]** show the output of a 7-bit up counter running at 2 ∗ base_period seconds (counter wraps).
    - Pattern 3: **led[6:0]** show the output of a 7-bit down counter running at 1/8 ∗ base_period seconds (counter wraps).
    - Pattern 4: **led[6:0]** alternating between 1010101 and 0101010 by xoring the bits. This is running at a custom asymmetric period that can be seen in "Implementation Details."
3. State transitions. The following sequence needs to happen each time the push button is pressed:
    1. The binary code of the switches is displayed on **led[6:0]** for 1 second. There are no LED patterns shown during this time.
    2. : The next state is determined by the binary code of the switches (SW). If the switches specify a next state of 5 or greater, the next state is ignored and the current state is kept (the switch value is still displayed for 1 second even if it is 5 or greater).
    3. The next state implements the functionality from the pattern descriptions above and stays in this state until the switches are changed and the push button is pressed again

#### Conditioning the push button signal
The external push button signal needs to be conditioned to operate synchronously and correctly with the state machine that it will control. 

You will create a component called async_conditioner that does three things to the input signal:
1. Synchronizes the signal using two D flip-flops.
2. Debounces the signal.
3. Creates a single pulse with a period of 1 system clock no matter how long the push button is pressed or how many times it bounces.

## System Architecture
#### LED Patterns System Architecture Diagram

![System_Arch](assets/lab04_system_arch_diagram_img.png)

* The Clock Gen component outputs various "clocks" at multiples of the incoming signal "base_period" which is a fixed point (u8.7) value in seconds.
* The Pattern components each generate the specified  patterns for the LEDs and update their output at the rate determined by their incoming "clock" which is one of the multiples of base_period. Each output is fed into the FSM.
* The Async Conditioner synchronizes and debounces one of the buttons on the DE10 to provide a reliable way to change between the LED patterns.
* The LED Output FSM takes in all the different LED patterns and chooses which one to send to the LED display based on the various input and control signals. This could also include displaying the value in led_reg, which will be controlled by software.

#### LED Output FSM State Diagram

![FSM_Diagram](assets/lab04_led_output_fsm_diagram_img.png)

##### Key Points
* The reset state is to display Pattern 0.
* If hps_led_control = 1, the LEDs are set by the value in led_reg.
* When in one of the 5 pattern states, the FSM will remain in that state until push_button = 1.
* When push_button = 1, the FSM enters the Switch Display state for 1 second while the value of the DE10's switches are displayed on the LEDs. Then, if the value of the switches is less than 5, the FSM enters the pattern state corresponding to the switch values. Otherwise, it returns to the last pattern state it was in.

## Implementation Details
For my custom LED pattern, I implemented a simple toggling display where the LEDs would alternate between "1010101" and "0101010" through the xor operator. The rate at which they were toggling was a "assymetric" and can be seen in the following image as the signal labeled "base_custom_out"

![Clock_Gen](assets/lab-4_clock_gen_waveform.png)
