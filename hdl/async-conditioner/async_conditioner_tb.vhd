-------------------------------------------------
--
-- EELE 467: HW 8 - Async Conditioner Testbench
--
-- Griffin Short
--
-------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use work.print_pkg.all;
use work.assert_pkg.all;
use work.tb_pkg.all;

entity async_conditioner_tb is
end entity;

architecture async_conditioner_tb_arch of async_conditioner_tb is


	component async_conditioner is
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
	end component async_conditioner;


	signal clk_tb : std_logic := '0';
	signal rst_tb : std_logic := '1';

	signal async_tb : std_logic := '0';
	signal sync_tb  : std_logic := '0';

	constant ONE_MICROSECOND : time := 1 us;

begin

	DUT_ASYNC_COND : component async_conditioner
		generic map (
			CLK_FREQUENCY => (1 sec / CLK_PERIOD),
			DEBOUNCE_TIME => ONE_MICROSECOND
		)
		port map (
			clk   => clk_tb,
			rst   => rst_tb,
			async => async_tb,
			sync  => sync_tb
		);
	

	clk_tb <= not clk_tb after (CLK_PERIOD / 2);
	rst_tb <= '0' after 50 ns;
	
	stimulus_and_checker : process is

	begin

		wait_for_clock_edges(clk_tb, 10); -- Wait for reset
	
		---------------------------------------------------------------------------	
		print("test: rising input with bounce");
		wait for 0.25 * CLK_PERIOD;	  -- Send input high asynchronously
		async_tb <= '1';

		wait_for_clock_edges(clk_tb, 4);  -- Wait for logic latency to output one pulse
		assert_eq(sync_tb, '1', "Sync should be '1' after initial rising edge");

		wait_for_clock_edge(clk_tb);
		assert_eq(sync_tb, '0', "Sync should be '0' after a single pulse");
		wait for 0.25 * CLK_PERIOD;
		async_tb <= '0';		  -- Send input low asynchr.

		for clk_cycle in 1 to 5 loop
			wait_for_clock_edge(clk_tb);
			assert_eq(sync_tb, '0', "Sync should be '0' after pulse during debounce period");
		end loop;
		wait for 0.25 * CLK_PERIOD;
		async_tb <= '1';		  -- Send input high asynchr.

		for clk_cycle in 1 to 5 loop
			wait_for_clock_edge(clk_tb);
			assert_eq(sync_tb, '0', "Sync should be '0' after pulse during debounce period");
		end loop;
		wait for 0.25 * CLK_PERIOD;
		async_tb <= '0';		  -- Send input low asynchr.
			
		for clk_cycle in 1 to 5 loop
			wait_for_clock_edge(clk_tb);
			assert_eq(sync_tb, '0', "Sync should be '0' after pulse during debounce period");
		end loop;
		wait for 0.25 * CLK_PERIOD;
		async_tb <= '1';		  -- Send input high asynch.
		assert_eq(sync_tb, '0', "Sync should be '0' after pulse during debounce period");
		
		for clk_cycles in 1 to 30 loop    -- 30 clock cycles left in debounce window
			wait_for_clock_edge(clk_tb);
			assert_eq(sync_tb, '0', "Sync should be '0' after pulse during debounce period");
		end loop;
		--wait for ONE_MICROSECOND;	  -- Hold input high outside of debounce time
						  -- One_pulse should ignore this sustained high
		
		-------------------------------------------------------------------
		print("test: falling edge on input after debounce period ends");
		for clk_cycles in 1 to 5 loop
			wait_for_clock_edge(clk_tb);
			assert_eq(sync_tb, '0', "Sync should be '0' when high input has been held. Need to press again.");
		end loop;

		wait_for_clock_edge(clk_tb);
		wait for 0.25 * CLK_PERIOD;
		async_tb <= '0';		  -- Send input low asynch.
	
		for clk_cycle in 1 to 5 loop
			wait_for_clock_edge(clk_tb);
			assert_eq(sync_tb, '0', "Sync should be '0' after falling edge on input");
		end loop;
		wait for 0.25 * CLK_PERIOD;
		async_tb <= '1';		  -- Send input high asynch.
						  -- Debouncer should ignore after a recent falling input
	
		for clk_cycle in 1 to 5 loop
			wait_for_clock_edge(clk_tb);
			assert_eq(sync_tb, '0', "Sync should be '0' during debounce period after falling edge");
		end loop; 	
		wait for 0.25 * CLK_PERIOD;
		async_tb <= '0';		  -- Send input low asynch.
		
		--------------------------------------------------------------------
		wait for ONE_MICROSECOND;

		print("test: second rising input");

		wait_for_clock_edge(clk_tb);
		wait for 0.25 * CLK_PERIOD;	
		async_tb <= '1';		  -- Send input high asynch.

		wait_for_clock_edges(clk_tb, 4);
		assert_eq(sync_tb, '1', "Sync should be '1' after initial rising edge");
		wait_for_clock_edges(clk_tb, 10); -- Extend waveform

		std.env.finish;

	end process;







end architecture async_conditioner_tb_arch;
