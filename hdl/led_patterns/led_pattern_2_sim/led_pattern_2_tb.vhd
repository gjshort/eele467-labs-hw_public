------------------------------------------------
--
-- EELE 467: Lab 4 - LED Pattern 2 Testbench
--
-- Griffin Short
--
------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity led_pattern_2_tb is
end entity;

architecture led_pattern_2_tb_arch of led_pattern_2_tb is
	
	
	
	component led_pattern_2 is
		port (
			clk		  : in std_logic;
			rst		  : in std_logic;
			transition_period : in std_logic;
			led_vector        : out std_logic_vector(6 downto 0)
		);
	end component led_pattern_2;

	signal clk_tb : std_logic := '0';
	signal rst_tb : std_logic := '1';
	
	signal transition_p_tb : std_logic := '0';
	signal led_vector_tb   : std_logic_vector(6 downto 0);

begin
	
	DUT : component led_pattern_2 
		port map (
			clk 		  => clk_tb,
			rst 		  => rst_tb,
			transition_period => transition_p_tb,
			led_vector 	  => led_vector_tb
		);	

	clk_tb <= not clk_tb after (CLK_PERIOD / 2);
	rst_tb <= '0' after 50 ns;

	transition_p_tb <= not transition_p_tb after CLK_PERIOD;

end architecture;
