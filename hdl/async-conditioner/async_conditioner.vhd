----------------------------------------
--
-- EELE 467: HW 8 - Async Conditioner
--
-- Griffin Short
--
----------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity async_conditioner is
	generic (
		CLK_FREQUENCY : positive := 50_000_000;
		DEBOUNCE_TIME : time     := 100 ms
	);
	port (
		clk   : in  std_logic;
		rst   : in  std_logic;
		async : in  std_logic;
		sync  : out std_logic
	);
end entity async_conditioner;

architecture async_conditioner_arch of async_conditioner is

begin

end architecture async_conditioner_arch;
