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
		base_period         : in  unsigned(7 downto 0); -- [u8.7] seconds
		base_period_half    : out std_logic;
		base_period_quarter : out std_logic;
		base_period_double  : out std_logic;
		base_period_eighth  : out std_logic;
		base_period_custom  : out std_logic
	);
end entity clock_gen;

architecture clock_gen_arch of clock_gen is

	-- Since base_period is [u8.7] seconds, we can think of it as just
	-- an integer multiple of the smallest number it can represent: 2e-7.
	--   => # of clocks per unit base_period =  f_clk * 2^(-7)
	--					 = 50 MHz * 2^(-7)
	--					 = 390,625
	constant MIN_BASE_CLOCKS : natural := SYSTEM_CLK_FREQUENCY / (2 ** 7);

begin



end architecture;
