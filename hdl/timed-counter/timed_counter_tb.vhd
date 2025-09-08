-------------------------------------
--
-- EELE 467 HW 6: Timed Counter
--
-- Griffin Short
--
-------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use work.print_pkg.all;
use work.assert_pkg.all;
use work.tb_pkg.all;

entity timed_counter_tb is
end entity;

architecture testbench of timed_counter_tb is

	component timed_counter is
		generic (
			CLK_FREQUENCY : natural := 50_000_000;
			COUNT_TIME    : time
		);
		port (
			clk    : in  std_logic;
			enable : in  boolean;
			done   : out boolean
		);
	end component;

	signal clk_tb : std_logic := '0';

	signal enable_100ns_tb : boolean := false;
	signal done_100ns_tb   : boolean;

	constant HUNDRED_NS : time := 100 ns;

begin

end architecture testbench;
