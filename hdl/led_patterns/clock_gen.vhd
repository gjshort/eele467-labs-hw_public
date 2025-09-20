----------------------------------------------------
--
-- EELE 467: Lab 4 - Clock Gen for LED Patterns
--
-- Griffin Short
--
-- Outputs toggle at their specified multiple of
-- base period. So the output period is really 
-- double that, but receiving components just need
-- to see some level shift, not a rising edge.
--
----------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity clock_gen is
	generic (
		SYSTEM_CLK_FREQUENCY : natural := 50_000_000
	);
	port (
		base_period             : in  unsigned(7 downto 0); -- [u8.7] seconds
		base_period_out         : out std_logic;
		base_period_half_out    : out std_logic;
		base_period_quarter_out : out std_logic;
		base_period_double_out  : out std_logic;
		base_period_eighth_out  : out std_logic
		--base_period_custom_out  : out std_logic
	);
end entity clock_gen;

architecture clock_gen_arch of clock_gen is

	-- Since base_period is [u8.7] seconds, we can think of it as just
	-- an integer multiple of the smallest number it can represent: 2e-7.
	--   => # of clocks per unit base_period =  f_clk * 2^(-7)
	--					 = 50 MHz * 2^(-7)
	--					 = 390,625
	constant MIN_BASE_CLOCKS : natural := SYSTEM_CLK_FREQUENCY / (2 ** 7);

	signal base_count         : unsigned(26 downto 0); -- Max: 99,609,375 clock cycles @ 50 MHz for [u8.7] secs 
	signal base_half_count    : unsigned(25 downto 0); -- Max: 49,804,687
	signal base_quarter_count : unsigned(24 downto 0); -- Max: 24,902,343
	signal base_double_count  : unsigned(27 downto 0); -- Max: 199,218,750
	signal base_eighth_count  : unsigned(23 downto 0); -- Max: 12,451,171
	--signal base_custom_count  : unsigned;

begin

	base_count <= (base_period) * (MIN_BASE_CLOCKS);
	


end architecture;
