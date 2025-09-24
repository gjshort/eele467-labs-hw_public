----------------------------------------------
--
-- EELE 467: Lab 4 - LED Patterns Component
--
-- Griffin Short
--
----------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_patterns is
	generic (
		SYSTEM_CLK_FREQUENCY : natural := 50_000_000;
	);
	port (
		clk 		: in std_logic;
		rst 		: in std_logic;
		push_button 	: in std_logic;
		switches 	: in std_logic_vector(3 downto 0);
		hps_led_control : in boolean;
		base_period 	: in unsigned(7 downto 0) -- [u8.7]
		led_reg 	: in std_logic_vector(7 downto 0);
		led 		: out std_logic_vector(7 downto 0)
	);
end entity led_patterns;

architecture led_patterns_arch of led_patterns is
	
	component clock_gen is
		generic (
			SYSTEM_CLK_FREQUENCY : natural := 50_000_000
		);
		port (
			clk			: in  std_logic;
			rst			: in  std_logic;	
			base_period             : in  unsigned(7 downto 0); -- [u8.7] seconds
			base_period_out         : out std_logic := '0';
			base_period_half_out    : out std_logic := '0';
			base_period_quarter_out : out std_logic := '0';
			base_period_double_out  : out std_logic	:= '0';
			base_period_eighth_out  : out std_logic := '0';
			base_period_custom_out  : out std_logic := '0'
		);
	end component clock_gen;
	
	signal base_period_int	       : std_logic := '0';
	signal base_period_half_int    : std_logic := '0';
	signal base_period_quarter_int : std_logic := '0';
	signal base_period_double_int  : std_logic := '0';
	signal base_period_eighth_int  : std_logic := '0';
	signal base_period_custom_int  : std_logic := '0';
	
	
	component led_pattern_0 is
		port (
			clk		  : in std_logic;
			rst		  : in std_logic;
			transition_period : in std_logic;
			led_vector        : out std_logic_vector(6 downto 0)
		);
	end component led_pattern_0;

	signal led_vector_pat_0 : std_logic_vector(6 downto 0) := "0000000";
	
	
	component led_pattern_1 is
		port (
			clk		  : in std_logic;
			rst		  : in std_logic;
			transition_period : in std_logic;
			led_vector        : out std_logic_vector(6 downto 0)
		);
	end component led_pattern_1;

	signal led_vector_pat_1 : std_logic_vector(6 downto 0) := "0000000";

	
	component led_pattern_2 is
		port (
			clk		  : in std_logic;
			rst		  : in std_logic;
			transition_period : in std_logic;
			led_vector        : out std_logic_vector(6 downto 0)
		);
	end component led_pattern_2;

	signal led_vector_pat_2 : std_logic_vector(6 downto 0) := "0000000";


	component led_pattern_3 is
		port (
			clk		  : in std_logic;
			rst		  : in std_logic;
			transition_period : in std_logic;
			led_vector        : out std_logic_vector(6 downto 0)
		);
	end component led_pattern_3;

	signal led_vector_pat_3 : std_logic_vector(6 downto 0) := "0000000";

	
	component led_pattern_4 is
		port (
			clk		  : in std_logic;
			rst		  : in std_logic;
			transition_period : in std_logic;
			led_vector        : out std_logic_vector(6 downto 0)
		);
	end component led_pattern_4;
	
	signal led_vector_pat_4 : std_logic_vector(6 downto 0) := "0000000";

	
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

	signal push_button_sync : std_logic := '0';	

begin

	CLK_GEN : component clock_gen
		generic map (
			SYSTEM_CLK_FREQUENCY => SYSTEM_CLK_FREQUENCY
		)
		port map (
			clk 			=> clk,
			rst 			=> rst,
			base_period 		=> base_period,
			base_period_out 	=> base_period_int,
			base_period_half_out 	=> base_period_half_int,
			base_period_quarter_out => base_period_quarter_int,
			base_period_double_out 	=> base_period_double_int,
			base_period_eighth_out 	=> base_period_eighth_int,
			base_period_custom_out 	=> base_period_custom_int
		);

	
	PAT_0 : component led_pattern_0  -- PATTERN 0 runs at 1/2 base period
		port map (
			clk 		  => clk,
			rst 		  => rst,
			transition_period => base_period_half_int,
			led_vector 	  => led_vector_pat_0
		);

	
	PAT_1 : component led_pattern_1  -- PATTERN 1 runs at 1/4 base period
		port map (
			clk 		  => clk,
			rst 		  => rst,
			transition_period => base_period_quarter_int,
			led_vector 	  => led_vector_pat_1
		);
	

	PAT_2 : component led_pattern_2  -- PATTERN 2 runs at 2* base period
		port map (
			clk 		  => clk,
			rst 		  => rst,
			transition_period => base_period_double_int,
			led_vector 	  => led_vector_pat_2
		);

	
	PAT_3 : component led_pattern_3 -- PATTERN 3 runs at 1/8 base period
		port map (
			clk 		  => clk,
			rst 		  => rst,
			transition_period => base_period_double_int,
			led_vector 	  => led_vector_pat_3
		);

	
	PAT_4 : component led_pattern_4 -- PATTERN 4 runs at custom mult. of base period
		port map (
			clk 		  => clk,
			rst 		  => rst,
			transition_period => base_period_double_int,
			led_vector 	  => led_vector_pat_4
		);


	ASYNC_COND : component async_conditioner
		generic map (
			CLK_FREQUENCY => SYSTEM_CLK_FREQUENCY,
			DEBOUNCE_TIME => 100 ms
		)
		port map (
			clk   => clk,
			rst   => rst,
			async => push_button,
			sync  => push_button_sync
		);
	


end architecture led_patterns_arch;	
