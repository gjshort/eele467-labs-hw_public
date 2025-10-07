-- altera vhdl_input_version vhdl_2008

--------------------------------------
--
-- EELE 467: Lab 4 - LED Pattern 3
--
-- Griffin Short
--
-- LEDs display 7-bit down counter.
-- Updates occur on rising edge of
-- 'transition period'
--
--------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_pattern_3 is
	port (
		clk		  : in std_logic;
		rst		  : in std_logic;
		transition_period : in std_logic;
		led_vector        : out std_logic_vector(6 downto 0)
	);
end entity led_pattern_3;

architecture led_pattern_3_arch of led_pattern_3 is

	signal current_clock : std_logic := '0';
	signal last_clock    : std_logic := '0';
	signal detect_edge   : std_logic := '0';

	signal led_vector_int : unsigned(6 downto 0) := "1111111";

begin

	detect_edge <= (current_clock and (not last_clock));
	led_vector  <= std_logic_vector(led_vector_int);

	TRANSITION : process(clk, rst) is

	begin

		if(rst = '1') then
			current_clock <= '0';
			last_clock    <= '0';
		elsif(rising_edge(clk)) then
			current_clock  <= transition_period;
			last_clock     <= current_clock;
			if(detect_edge = '1') then

				if(led_vector_int = "0000000") then
					led_vector_int <= "1111111";
				else
					led_vector_int <= led_vector_int - 1;
				end if;

			end if;
		end if;

	end process;


end architecture led_pattern_3_arch;
