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
	constant COUNTER_LIMIT : natural := ((CLK_FREQUENCY * COUNT_TIME) / 1 sec);
	
	signal counter : natural range 0 to COUNTER_LIMIT := 0;

begin

end architecture timed_counter_arch;
