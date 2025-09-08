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

	-- CLK_PERIOD = 20 ns
	dut_100ns_counter : component timed_counter
		generic map (
			CLK_FREQUENCY => (1 sec/ CLK_PERIOD),
			COUNT_TIME    => HUNDRED_NS
		)
		port map (
			clk    => clk_tb,
			enable => enable_100ns_tb,
			done   => done_100ns_tb
		);

	clk_tb <= not clk_tb after (CLK_PERIOD / 2);


	stimuli_and_checker : process
	begin

	-------------------------------------	
	-- test 100 ns timer when it's enabled (first timing diagram on handout)
	print("Testing 100 ns timer: enabled");
	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= true;

	-- Check 5 clock periods for timer (100 ns) + 1 period for "done" output
	for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
	end loop;
	-------------------------------------


	std.env.finish;

	end process stimuli_and_checker;




end architecture testbench;


















