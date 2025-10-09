-----------------------------------------------------
--
-- EELE 467: Lab 6 - LED Patterns Avalon Bus Wrapper
--
-- Griffin Short
--
-----------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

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
	signal hps_led_control_mmr : std_logic_vector(31 downto 0) := x"00000000";
	signal base_period_mmr     : std_logic_vector(31 downto 0) := x"00000040"; -- default 1/2 second base period
	signal led_reg_mmr         : std_logic_vector(31 downto 0) := x"00000000";

	-- REGISTER TO FABRIC CONVERSION SIGNALS (may be optimized out, but don't care) --
	signal hps_led_control_int : boolean;
	signal base_period_int     : unsigned(7 downto 0); -- [u8.7]
	signal led_reg_int	   : std_logic_vector(7 downto 0);

begin

	hps_led_control_int 	<= unsigned(hps_led_control_mmr) > x"00000000"; -- Convert LSB to boolean
	base_period_int 	<= unsigned(base_period_mmr(7 downto 0)); -- slice off lower byte of register 
	led_reg_int 		<= led_reg_mmr(7 downto 0);   		 -- slice off lower byte of register

	LED_PAT_FAB : component led_patterns
		generic map (
			SYSTEM_CLK_FREQUENCY => FPGA_CLK1_FREQUENCY
		)
		port map (
			clk => clk,
			rst => rst,
			push_button => push_button,
			switches => switches,
			hps_led_control => hps_led_control_int,
			base_period => base_period_int,
			led_reg => led_reg_int,
			led => led
		);


	-- SPECIFIED REGISTER WILL OUTPUT ITS CONTENTS TO AVALON BUS --	
	avalon_reg_read : process(clk, avs_read) is

	begin

		if(rising_edge(clk) and avs_read = '1') then 
			case(avs_address) is
				when "00"   => avs_readdata <= hps_led_control_mmr;
				when "01"   => avs_readdata <= base_period_mmr;
				when "10"   => avs_readdata <= led_reg_mmr;
				when others => avs_readdata <= x"00000000";
			end case;
		end if;
	

	end process;


	-- SPECIFIED REGISTER WILL BE WRITTEN TO WITH CONTENTS OF AVALON BUS --
	avalon_reg_write : process(clk, rst, avs_write) is

	begin
		if(rst = '1') then
			hps_led_control_mmr <= x"00000000";
			base_period_mmr	    <= x"00000040";
			led_reg_mmr	    <= x"00000000";
		elsif(rising_edge(clk) and avs_write = '1') then
			case(avs_address) is
				when "00"   => hps_led_control_mmr <= avs_writedata;
				when "01"   => base_period_mmr 	   <= avs_writedata;
				when "10"   => led_reg_mmr 	   <= avs_writedata;
				when others => null;
			end case;
		end if;
	end process;














end architecture led_patterns_avalon_arch;
