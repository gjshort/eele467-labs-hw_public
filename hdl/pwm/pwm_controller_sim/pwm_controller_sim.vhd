---------------------------------------
--
-- EELE 467: HW 12 - PWM Controller TB
--
-- Griffin Short
--
---------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity pwm_controller_tb is
end entity;

architecture testbench of pwm_controller_tb is

	component pwm_controller is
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
	end component pwm_controller;

	
	signal clk_tb : std_logic := '0';
	signal rst_tb : std_logic := '1';

	signal period_tb     : unsigned(17 downto 0) := "000000000000000010"; -- ~488 ns period (rounded to 500)
	signal duty_cycle_tb : unsigned(20 downto 0) := "010000000000000000000"; -- 50 % duty cycle

	signal output_tb : std_logic := '0';	

begin

	rst_tb <= '0' after 50 ns;
	clk_tb <= not clk_tb after 10 ns;

	DUT : component pwm_controller
		port map (
			clk        => clk_tb,
			rst        => rst_tb,
			period     => period_tb,
			duty_cycle => duty_cycle_tb,
			output     => output_tb
		);

	
	TEST : process is

	begin
		-- 50 % duty cycle
		wait for 10 us;

		duty_cycle_tb <= "000100000000000000000"; -- 12.5 % duty cycle
		wait for 10 us;

		duty_cycle_tb <= "011100000000000000000"; -- 87.5 % duty cycle
		wait for 10 us;

		duty_cycle_tb <= "100000000000000000000"; -- 100 % duty cycle
		wait for 10 us;		

		duty_cycle_tb <= "000000000000000000001"; -- Sub-clock duty cycle
		wait for 10 us;
	
		duty_cycle_tb <= "000000000000000000000"; -- 0 % duty cycle
		wait for 10 us;

		duty_cycle_tb <= "100000100010000000001"; -- > 100 % duty cycle
		wait for 10 us;
	
		duty_cycle_tb <= "001100000000000000000"; -- 37.5 % duty cycle
		wait for 20 us;

		period_tb     <= "000000000000000110";    -- ~1465 ns period
		wait for 20 us;

		period_tb     <= "000000000000000001";    -- ~244 ns period
		wait for 10 us;
	
		std.env.finish;


	end process;


end architecture testbench;
