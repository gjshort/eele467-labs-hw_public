--------------------------------------
--
-- EELE 467 HW 8: Input debouncer
--
-- Griffin Short
--
--------------------------------------

library ieee.
use ieee.std_logic_1164.all;

entity debouncer is
	generic (
		CLK_FREQUENCY : positive := 50_000_000;
		DEBOUNCE_TIME : time     := 100 ms;
	);
	port (
		clk       : in  std_logic;
		rst       : in  std_logic;
		input     : in  std_logic;
		debounced : out std_logic
	);
end entity debouncer;

architecture debouncer_arch of debouncer is

begin

end architecture debouncer_arch;
