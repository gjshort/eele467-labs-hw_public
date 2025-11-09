-------------------------------------
--
-- EELE 467: HW 12 - PWM Controller
--
-- Griffin Short
--
-------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_controller is
	generic (
		CLK_PERIOD : time := 20 ns
	);
	port (
		clk        : in  std_logic;
		rst        : in  std_logic;
		-- PWM period in milliseconds
		period     : in  unsigned(17 downto 0); -- [u18.12]
		-- Duty cycle between [0 1]. Out of range 
		-- values are hard-limited
		duty_cycle : in  unsigned(20 downto 0); -- [u21.20]
		output 	   : out std_logic
	);
end entity pwm_controller;

architecture pwm_controller_arch of pwm_controller is

begin

end architecture pwm_controller_arch;
