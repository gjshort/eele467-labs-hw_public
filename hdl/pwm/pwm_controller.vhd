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

	-- A [u18.12] ms period is equivalent to an integer multiple of
	-- about 244 ns. Given a clock period of 20 ns, round to 240 ns.
	-- Therefore the period of the PWM is an integer multiple of 
	-- 12 system clock periods. The range of these integers for
	-- [u18.12] is 0 to 262,143, which yields a final clock period
	-- count range of 0 to 3,145,716.
	constant MIN_CLKS_PER_PERIOD : unsigned(3 downto 0) := "1100";
	signal PERIOD_CLK_COUNT : unsigned(23 downto 0); 

begin
	
	PERIOD_CLK_COUNT <= resize(period * MIN_CLKS_PER_PERIOD, 24); 

end architecture pwm_controller_arch;
