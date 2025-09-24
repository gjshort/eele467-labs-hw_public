-------------------------------------
--
-- EELE 467 HW 6: Timed Counter TB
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
	signal enable_200ns_tb : boolean := false;
	signal done_200ns_tb   : boolean;

	constant HUNDRED_NS     : time := 100 ns;
	constant TWO_HUNDRED_NS : time := 200 ns;

	-------- PREDICT COUNTER PROC ---------
	procedure predict_counter_done (
		constant COUNT_TIME  : in time;
		constant ENABLE	     : in boolean;
		constant DONE	     : in boolean;
		constant CLOCK_CYCLE : in natural
	) is

		constant COUNT_TIME_CLOCK_CYCLES : natural := (COUNT_TIME / CLK_PERIOD);

	begin
		if ENABLE then
			if CLOCK_CYCLE < COUNT_TIME_CLOCK_CYCLES then
				assert_false(DONE, "Done should be false: counter in progress");
			elsif CLOCK_CYCLE = COUNT_TIME_CLOCK_CYCLES then
				assert_true(DONE, "Done should be true: counter complete");
			else
				assert_failure("predict_counter_done only models a single timed_counter iteration.");
			end if;
		
		else
			assert_false(DONE, "Done should be false: counter not enabled");

		end if;

	end procedure;
	------- END PREDICT COUNTER PROC -------

begin

	-- CLK_PERIOD = 20 ns

	-- 100 ns Timer component
	dut_100ns_counter : component timed_counter
		generic map (
			CLK_FREQUENCY => (1 sec / CLK_PERIOD),
			COUNT_TIME    => HUNDRED_NS
		)
		port map (
			clk    => clk_tb,
			enable => enable_100ns_tb,
			done   => done_100ns_tb
		);

	-- 200 ns Timer component
	dut_200ns_counter : component timed_counter
		generic map (
			CLK_FREQUENCY => (1 sec / CLK_PERIOD),
			COUNT_TIME    => TWO_HUNDRED_NS
		)
		port map (
			clk    => clk_tb,
			enable => enable_200ns_tb,
			done   => done_200ns_tb
		);

	clk_tb <= not clk_tb after (CLK_PERIOD / 2);

	stimuli_and_checker : process
	begin

	----------------------------------- 100 NS TESTS ---------------------------------------------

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
	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= false;
	-------------------------------------

	-------------------------------------
	-- test for double 100 ns count
	print("Testing 2x 100 ns timer: enabled");
	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= true;

	-- Check 10 clock periods for timer (100 ns * 2) + 2 for "done" 2x
	for i in 0 to 1 loop
		for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
			wait_for_clock_edge(clk_tb);
			predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
		end loop;
	end loop;

	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= false;
	-------------------------------------

	-------------------------------------
	-- test for disabled counter
	print("Testing 2x 100 ns timer: disabled");
	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= false;

	for i in 0 to 1 loop
		for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
			wait_for_clock_edge(clk_tb);
			predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
		end loop;
	end loop;
	
	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= false;
	-------------------------------------

	-------------------------------------
	-- test for disabled, then enabled counter
	print("Testing 100 ns timer: disabled then enabled");
	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= true;

	-- Timer active for 2 clock periods
	for clock_cycle in 0 to 1 loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
	end loop;

	enable_100ns_tb <= false;

	-- Timer INactive for 2 clock periods
	for clock_cycle in 0 to 1 loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
	end loop;

	enable_100ns_tb <= true;
	

	-- Check 5 clock periods for timer (100 ns) + 1 period for "done" output
	for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
	end loop;

	wait_for_clock_edge(clk_tb);
	enable_100ns_tb <= false;
	-------------------------------------

	----------------------------------- END 100 NS TESTS -----------------------------------------

	
	----------------------------------- 200 NS TESTS ---------------------------------------------

	-------------------------------------	
	-- test 200 ns timer when it's enabled (first timing diagram on handout)
	print("Testing 200 ns timer: enabled");
	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= true;

	-- Check 10 clock periods for timer (200 ns) + 1 period for "done" output
	for clock_cycle in 0 to (TWO_HUNDRED_NS / CLK_PERIOD) loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(TWO_HUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
	end loop;
	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= false;
	-------------------------------------

	-------------------------------------
	-- test for double 200 ns count
	print("Testing 2x 200 ns timer: enabled");
	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= true;

	-- Check 20 clock periods for timer (200 ns * 2) + 2 for "done" 2x
	for i in 0 to 1 loop
		for clock_cycle in 0 to (TWO_HUNDRED_NS / CLK_PERIOD) loop
			wait_for_clock_edge(clk_tb);
			predict_counter_done(TWO_HUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
		end loop;
	end loop;

	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= false;
	-------------------------------------

	-------------------------------------
	-- test for disabled counter
	print("Testing 2x 200 ns timer: disabled");
	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= false;

	for i in 0 to 1 loop
		for clock_cycle in 0 to (TWO_HUNDRED_NS / CLK_PERIOD) loop
			wait_for_clock_edge(clk_tb);
			predict_counter_done(TWO_HUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
		end loop;
	end loop;
	
	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= false;
	-------------------------------------

	-------------------------------------
	-- test for disabled, then enabled counter
	print("Testing 200 ns timer: disabled then enabled");
	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= true;

	-- Timer active for 2 clock periods
	for clock_cycle in 0 to 1 loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(TWO_HUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
	end loop;

	enable_200ns_tb <= false;

	-- Timer INactive for 2 clock periods
	for clock_cycle in 0 to 1 loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(TWO_HUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
	end loop;

	enable_200ns_tb <= true;
	

	-- Check 10 clock periods for timer (200 ns) + 1 period for "done" output
	for clock_cycle in 0 to (TWO_HUNDRED_NS / CLK_PERIOD) loop
		wait_for_clock_edge(clk_tb);
		predict_counter_done(TWO_HUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
	end loop;

	wait_for_clock_edge(clk_tb);
	enable_200ns_tb <= false;
	-------------------------------------
	

	----------------------------------- END 200 NS TESTS -----------------------------------------


	-- Extend waveform
	wait_for_clock_edge(clk_tb);
	wait_for_clock_edge(clk_tb);

	std.env.finish;

	end process stimuli_and_checker;

end architecture testbench;


















