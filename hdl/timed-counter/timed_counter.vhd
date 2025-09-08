--------------------------------------------------
--
-- EELE 467: HW6 - Timed counter VHDL component
--
-- Griffin Short
--
--------------------------------------------------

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

begin

end architecture timed_counter_arch;
