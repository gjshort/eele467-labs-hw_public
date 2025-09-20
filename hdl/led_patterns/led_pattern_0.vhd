--------------------------------------
--
-- EELE 467: Lab 4 - LED Pattern 0
--
-- Griffin Short
--
--------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_pattern_0 is
	port (
		clk		  : std_logic;
		rst		  : std_logic;
		transition_period : std_logic;
		led_vector        : std_logic_vector(6 downto 0)
	)
end entity led_pattern_0;

architecture led_pattern_0_arch of led_pattern_0 is

	signal current_clock : std_logic := '0';
	signal last_clock    : std_logic := '0';
	signal detect_edge   : std_logic := '0';

	signal led_vector_int : std_logic_vector(6 downto 0) := "1000000";

begin

	detect_edge <= (current_clock and (not last_clock));
	led_vector  <= led_vector_int;

	TRANSITION : process(clk, rst) is

	begin

		if(rst = '1') then
			current_clock <= '0';
			last_clock    <= '0';
		elsif(rising_edge(clk)) then
			current_clock  <= transition_period;
			last_clock     <= current_clock;
			led_vector_int <= rotate_right(led_vector_int, 1);
		end if;

	end process;


end architecture led_pattern_0_arch;
	
