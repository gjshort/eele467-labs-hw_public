-----------------------------------------------------
--
-- EELE 467: Lab 6 - LED Patterns Avalon Bus Wrapper
--
-- Griffin Short
--
-----------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity led_patterns_avalon is
	port (
		clk : in std_logic;
		rst : in std_logic;
		
		-- avalon memory-mapped slave interface
		avs_read 	: in  std_logic;
		avs_write 	: in  std_logic;
		avs_address 	: in  std_logic_vector(1 downto 0); -- num of registers
		avs_readdata 	: out std_logic_vector(31 downto 0);
		avs_writedata 	: in  std_logic_vector(31 downto 0);

		-- external I/O; export to top level
		push_button	: in  std_logic;
		switches 	: in  std_logic_vector(3 downto 0);
		led 		: out std_logic_vector(7 downto 0)
	);
end entity led_patterns_avalon;

architecture led_patterns_avalon_arch of led_patterns_avalon is
	
	component led_patterns is
		generic (
			SYSTEM_CLK_FREQUENCY : natural := 50_000_000
		);
		port (
			clk 		: in std_logic;
			rst 		: in std_logic;
			push_button 	: in std_logic;
			switches 	: in std_logic_vector(3 downto 0);
			hps_led_control : in boolean;
			base_period 	: in unsigned(7 downto 0); -- [u8.7]
			led_reg 	: in std_logic_vector(7 downto 0);
			led 		: out std_logic_vector(7 downto 0)
		);
	end component led_patterns;

	constant FPGA_CLK1_FREQUENCY : natural := 50_000_000;


	-- MEMORY MAPPED REGISTERS --
	signal hps_led_control : std_logic_vector(31 downto 0) := x"00000000";
	signal base_period     : std_logic_vector(31 downto 0) := x"01000000"; -- default 1/2 second base period
	signal led_reg	       : std_logic_vector(31 downto 0) := x"00000000";

begin


	LED_PAT_FAB : component led_patterns
		generic map (
			SYSTEM_CLK_FREQUENCY => FPGA_CLK1_FREQUENCY
		)
		port map (
			clk => clk,
			rst => rst,
			push_button => push_button,
			switches => switches,
			hps_led_control =>
			base_period =>
			led_reg =>
			led => led
		);










end architecture led_patterns_avalon_arch;
