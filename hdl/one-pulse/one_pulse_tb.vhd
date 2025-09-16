----------------------------------------
--
-- EELE 467: HW 8 - One_Pulse Testbench
--
-- Griffin Short
--
---------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity one_pulse_tb is
end entity;

architecture one_pulse_tb_arch of one_pulse_tb is

	constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);

	-- STIMULUS SIGNALS
	signal clk_tb   : std_logic := '0';
	signal rst_tb   : std_logic := '1';
	signal input_tb : std_logic := '0';
	signal pulse_tb : std_logic;

	constant IDLE_CYCLES : natural := 20;
	constant HOLD_CYCLES : natural := 5;
	
	component one_pulse is
		port(
			clk   : in  std_logic;
			rst   : in  std_logic;
			input : in  std_logic;
			pulse : out std_logic := '0'
		);
	end component one_pulse;

begin

	DUT : component one_pulse 
		port map (
			clk   => clk_tb,
			rst   => rst_tb,
			input => input_tb,
			pulse => pulse_tb
		);
	
	rst_tb <= '0' after 50 ns; -- Hold reset for initial 50 ns
	clk_tb <= not clk_tb after (CLK_PERIOD / 2);


	stimulus_and_checker : process is

	begin

		wait_for_clock_edges(clk_tb, IDLE_CYCLES); -- Start input low for a bit

		-----------------------------
		print("test: sustained high input");
		
		wait_for_clock_edge(clk_tb);
		input_tb <= '1';		-- Send input high
	
		wait_for_clock_edge(clk_tb);
		assert_eq(pulse_tb, '1', "Pulse should be high 1 cycle after rising input");

		for clk_cycles in 1 to HOLD_CYCLES loop
			wait_for_clock_edge(clk_tb);
			assert_eq(pulse_tb, '0', "Pulse should be low while input held high");
		end loop;
		
		wait_for_clock_edge(clk_tb);
		input_tb <= '0';
		-----------------------------

		-----------------------------
		print("test: falling to sustained low input");
		
		wait_for_clock_edge(clk_tb);
		assert_eq(pulse_tb, '0', "Pulse should be low after falling input");

		for clk_cycles in 1 to HOLD_CYCLES loop	
			wait_for_clock_edge(clk_tb);
			assert_eq(pulse_tb, '0', "Pulse should be low while input held low");
		end loop;

		wait_for_clock_edge(clk_tb);
		----------------------------

		----------------------------
		print("test: repeated high inputs");

		wait_for_clock_edge(clk_tb);
		input_tb <= '1';

		wait_for_clock_edge(clk_tb);
		assert_eq(pulse_tb, '1', "Pulse should be high 1 cycle after rising input");
	
		input_tb <= '0';
		wait_for_clock_edge(clk_tb);
		assert_eq(pulse_tb, '0', "Pulse should be low after falling input");
	
		input_tb <= '1';
		wait_for_clock_edge(clk_tb);	
		assert_eq(pulse_tb, '1', "Pulse should be high 1 cycle after rising input");
	
		input_tb <= '0';
		wait_for_clock_edge(clk_tb);
		assert_eq(pulse_tb, '0', "Pulse should be low after falling input");

		---------------------------

		wait_for_clock_edges(clk_tb, HOLD_CYCLES); -- extend waveform

	
		std.env.finish;


	end process;



end architecture one_pulse_tb_arch;
