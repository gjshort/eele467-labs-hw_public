-- altera vhdl_input_version vhdl_2008

--------------------------------------------------
--
-- EELE 467: HW6 - Timed counter VHDL component
--
-- Griffin Short
--
--------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity timed_counter is
	generic (
		CLK_FREQUENCY : natural := 50_000_000;
		COUNT_TIME    : time
	);
	port (
		clk    : in  std_logic;
		enable : in  boolean;
		done   : out boolean
	);
end entity;

architecture timed_counter_arch of timed_counter is

	-- Number of clock cycles to count for the timer
	constant CLOCK_PERIOD  : time := (1 sec / CLK_FREQUENCY);
	constant COUNTER_LIMIT : natural := (COUNT_TIME / CLOCK_PERIOD);
	
	signal counter : natural range 0 to COUNTER_LIMIT := 0;

begin

	-- On clk edge:
	-- 	If counter is enabled  -> If limit reached     -> set 'done' and reset counter
	-- 			       -> If limit not reached -> increment counter and reset 'done'
	--	If counter is disabled -> Reset counter and 'done'

	COUNT : process(clk) is

	begin

		if(rising_edge(clk)) then
		
			if(enable = true) then
		
				if(counter = COUNTER_LIMIT) then
					done <= true;
					counter <= 0;
				else
					done <= false;
					counter <= (counter + 1);
				end if;

			else
				done <= false;
				counter <= 0;

			end if;
		
		end if;

	end process;

end architecture timed_counter_arch;
