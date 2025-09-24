------------------------------------------
--
-- EELE 467: Lab 4 - Clock_gen Testbench
--
-- Griffin Short
--
------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity clock_gen_tb is
end entity;

architecture clock_gen_tb_arch of clock_gen_tb is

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
			base_period_double_out  : out std_logic := '0';
			base_period_eighth_out  : out std_logic := '0';
			base_period_custom_out  : out std_logic := '0'
		);
	end component clock_gen;


	constant CLK_FREQUENCY  	    : natural := (1 sec / CLK_PERIOD);
	constant base_period_tb             : unsigned(7 downto 0) := "00000001"; --[u8.7] => 7.8125 ms
	
	signal   base_period_out_tb         : std_logic := '0';
	signal   base_period_half_out_tb    : std_logic := '0';	
	signal   base_period_quarter_out_tb : std_logic := '0';
	signal   base_period_eighth_out_tb  : std_logic := '0';
	signal	 base_period_double_out_tb  : std_logic := '0';
	signal   base_period_custom_out_tb  : std_logic := '0';
	
	signal   clk_tb : std_logic := '0';
	signal   rst_tb : std_logic := '1';

begin

	DUT : component clock_gen
		generic map (
			SYSTEM_CLK_FREQUENCY => CLK_FREQUENCY
		)
		port map (
			clk 			=> clk_tb,
			rst 			=> rst_tb,
			base_period 		=> base_period_tb,
			base_period_out 	=> base_period_out_tb,
			base_period_half_out    => base_period_half_out_tb,
			base_period_quarter_out => base_period_quarter_out_tb,
			base_period_double_out  => base_period_double_out_tb,
			base_period_eighth_out  => base_period_eighth_out_tb,
			base_period_custom_out  => base_period_custom_out_tb
		);

	clk_tb <= not clk_tb after (CLK_PERIOD / 2);
	rst_tb <= '0' after 50 ns;


end architecture clock_gen_tb_arch;
