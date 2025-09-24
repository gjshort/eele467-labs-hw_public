----------------------------------------------
--
-- EELE 467: Lab 4 - LED Output FSM Testbench
--
-- Griffin Short
--
----------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity led_output_fsm_tb is
end entity;

architecture led_output_fsm_tb_arch of led_output_fsm_tb is

	component led_output_fsm is
		generic (
			SYSTEM_CLK_FREQUENCY : natural := 50_000_000
		);
		port (
			clk 		: in  std_logic;
			rst 		: in  std_logic;
			push_button 	: in  std_logic;
			switches 	: in  std_logic_vector(3 downto 0);
			hps_led_control : in  boolean;
			led_reg 	: in  std_logic_vector(7 downto 0);
			base_period_sig : in  std_logic;
			pattern_0	: in  std_logic_vector(6 downto 0);	
			pattern_1	: in  std_logic_vector(6 downto 0);	
			pattern_2	: in  std_logic_vector(6 downto 0);
			pattern_3	: in  std_logic_vector(6 downto 0);
			pattern_4	: in  std_logic_vector(6 downto 0);
			led 		: out std_logic_vector(7 downto 0)
		);
	end component led_output_fsm;

	signal clk_tb : std_logic := '0';
	signal rst_tb : std_logic := '1';
	
	signal push_button_tb 	  : std_logic := '0';
	signal switches_tb 	  : std_logic_vector(3 downto 0) := "0000";
	signal hps_led_control_tb : boolean := false;
	signal led_reg_tb 	  : std_logic_vector(7 downto 0) := x"AA";
	signal base_period_sig_tb : std_logic := '0';
	signal pattern_0_tb	  : std_logic_vector(6 downto 0) := "0110110";	
	signal pattern_1_tb	  : std_logic_vector(6 downto 0) := "1000001";	
	signal pattern_2_tb	  : std_logic_vector(6 downto 0) := "0011100";
	signal pattern_3_tb	  : std_logic_vector(6 downto 0) := "1101011";
	signal pattern_4_tb	  : std_logic_vector(6 downto 0) := "0001000";
	signal led_tb 		  : std_logic_vector(7 downto 0) := x"00";
	
begin

	LED_FSM : component led_output_fsm
		generic map (
			SYSTEM_CLK_FREQUENCY => (1 sec / CLK_PERIOD)
		)
		port map (
			clk 		=> clk_tb,
			rst 		=> rst_tb,
			push_button 	=> push_button_tb,
			switches 	=> switches_tb,
			hps_led_control => hps_led_control_tb,
			led_reg 	=> led_reg_tb,
			base_period_sig => base_period_sig_tb,
			pattern_0 	=> pattern_0_tb,
			pattern_1 	=> pattern_1_tb,
			pattern_2 	=> pattern_2_tb,	
			pattern_3 	=> pattern_3_tb,
			pattern_4 	=> pattern_4_tb,
			led 		=> led_tb	
		);

	clk_tb <= not clk_tb after (CLK_PERIOD / 2);
	rst_tb <= '0' after (CLK_PERIOD * 3);
	base_period_sig_tb <= not base_period_sig_tb after (CLK_PERIOD * 4);
	
	STIMULI : process is

	begin
		-----------------------------------
		print("HPS Control");
		wait_for_clock_edge(clk_tb);
		hps_led_control_tb <= true;
		wait_for_clock_edges(clk_tb, 15);
		-----------------------------------
		print("HPS Control -> Pattern 0 -> Pattern 1");
		hps_led_control_tb <= false;
		wait_for_clock_edges(clk_tb, 15);
		switches_tb <= "0001";
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '1';
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '0';
		wait until (led_tb(6 downto 0) = pattern_1_tb);
		wait_for_clock_edges(clk_tb, 15);
		-----------------------------------
		print("Pattern 1 -> Pattern 2");		
		wait_for_clock_edges(clk_tb, 15);
		switches_tb <= "0010";
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '1';
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '0';
		wait until (led_tb(6 downto 0) = pattern_2_tb);
		wait_for_clock_edges(clk_tb, 15);
		-----------------------------------
		print("Pattern 2 -> Invalid Switch -> Pattern 2");		
		wait_for_clock_edges(clk_tb, 15);
		switches_tb <= "1100";
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '1';
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '0';
		wait until (led_tb(6 downto 0) = pattern_2_tb);
		wait_for_clock_edges(clk_tb, 15);
		-----------------------------------				
		print("Pattern 2 -> Pattern 3 -> Pattern 4");		
		wait_for_clock_edges(clk_tb, 15);
		switches_tb <= "0011";
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '1';
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '0';
		wait until (led_tb(6 downto 0) = pattern_3_tb);
		wait_for_clock_edges(clk_tb, 15);
	
		switches_tb <= "0100";
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '1';
		wait_for_clock_edge(clk_tb);
		push_button_tb <= '0';
		wait until (led_tb(6 downto 0) = pattern_4_tb);
		wait_for_clock_edges(clk_tb, 15);
		-----------------------------------
		print("Pattern 4 -> HPS Control");
		wait_for_clock_edges(clk_tb, 15);
		hps_led_control_tb <= true;
		wait_for_clock_edges(clk_tb, 15);
		-----------------------------------

		std.env.finish;

	end process;


end architecture;
