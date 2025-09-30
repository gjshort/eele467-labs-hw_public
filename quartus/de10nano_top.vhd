-- SPDX-License-Identifier: MIT
-- Copyright (c) 2024 Ross K. Snider, Trevor Vannoy.  All rights reserved.
----------------------------------------------------------------------------
-- Description:  Top level VHDL file for the DE10-Nano
----------------------------------------------------------------------------
-- Author:       Ross K. Snider, Trevor Vannoy
-- Company:      Montana State University
-- Create Date:  September 1, 2017
-- Revision:     1.0
-- License: MIT  (opensource.org/licenses/MIT)
----------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library altera;
use altera.altera_primitives_components.all;

-----------------------------------------------------------
-- Signal Names are defined in the DE10-Nano User Manual
-- http://de10-nano.terasic.com
-----------------------------------------------------------
entity de10nano_top is
  port (
    ----------------------------------------
    --  Clock inputs
    --  See DE10 Nano User Manual page 23
    ----------------------------------------
    --! 50 MHz clock input #1
    fpga_clk1_50 : in    std_logic;
    --! 50 MHz clock input #2
    fpga_clk2_50 : in    std_logic;
    --! 50 MHz clock input #3
    fpga_clk3_50 : in    std_logic;

    ----------------------------------------
    --  Push button inputs (KEY)
    --  See DE10 Nano User Manual page 24
    --  The KEY push button inputs produce a '0'
    --  when pressed (asserted)
    --  and produce a '1' in the rest (non-pushed) state
    ----------------------------------------
    push_button_n : in    std_logic_vector(1 downto 0);

    ----------------------------------------
    --  Slide switch inputs (SW)
    --  See DE10 Nano User Manual page 25
    --  The slide switches produce a '0' when
    --  in the down position
    --  (towards the edge of the board)
    ----------------------------------------
    sw : in    std_logic_vector(3 downto 0);

    ----------------------------------------
    --  LED outputs
    --  See DE10 Nano User Manual page 26
    --  Setting LED to 1 will turn it on
    ----------------------------------------
    led : out   std_logic_vector(7 downto 0);

    ----------------------------------------
    --  GPIO expansion headers (40-pin)
    --  See DE10 Nano User Manual page 27
    --  Pin 11 = 5V supply (1A max)
    --  Pin 29 - 3.3 supply (1.5A max)
    --  Pins 12, 30 GND
    ----------------------------------------
    gpio_0 : inout std_logic_vector(35 downto 0);
    gpio_1 : inout std_logic_vector(35 downto 0);

    ----------------------------------------
    --  Arudino headers
    --  See DE10 Nano User Manual page 30
    ----------------------------------------
    arduino_io      : inout std_logic_vector(15 downto 0);
    arduino_reset_n : inout std_logic
  );
end entity de10nano_top;

architecture de10nano_arch of de10nano_top is

	constant FPGA_CLK1_FREQ : natural := 50_000_000;

	component led_patterns is
	generic (
		SYSTEM_CLK_FREQUENCY : natural := 50_000_000
	);
	port (
		clk 		: in std_logic;
		rst 		: in std_logic;
		push_button 	: in std_logic;
		switches 	: in std_logic_vector(3 downto 0);
		hps_led_control : in boolean;
		base_period 	: in unsigned(7 downto 0); -- [u8.7]
		led_reg 	: in std_logic_vector(7 downto 0);
		led 		: out std_logic_vector(7 downto 0)
	);
	end component led_patterns;

	signal push_button_0 : std_logic;
	signal push_button_1 : std_logic;
	
	-- Temp for lab 4
	constant hps_led_control : boolean := false;
	constant base_period_reg : unsigned(7 downto 0) := "00100000"; -- [u8.7] = 0.25 sec
	constant led_reg 		  : std_logic_vector(7 downto 0) := x"00";
	
begin

----------- LAB 2 -------------------
  -- Add VDHL code to connect the four switches (SW) to four LEDs
  --led(3 downto 0) <= sw(3 downto 0);
  --led(7 downto 4) <= "0000";
-------------------------------------
	
	push_button_0 <= not push_button_n(0);
	push_button_1 <= not push_button_n(1);
	
	LED_PAT : component led_patterns
		generic map (
			SYSTEM_CLK_FREQUENCY => FPGA_CLK1_FREQ
		)
		port map (
			clk 			    => fpga_clk1_50,
			rst 				 => push_button_0,
			push_button 	 => push_button_1,
			switches 		 => sw,
			hps_led_control => hps_led_control,
			base_period 	 => base_period_reg,
			led_reg 			 => led_reg,
			led 				 => led
		);
  
end architecture de10nano_arch;
