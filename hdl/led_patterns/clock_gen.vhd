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
		clk			: in  std_logic;
		rst			: in  std_logic;	
		base_period             : in  unsigned(7 downto 0); -- [u8.7] seconds
		base_period_out         : out std_logic := '0';
		base_period_half_out    : out std_logic := '0';
		base_period_quarter_out : out std_logic := '0'
		--base_period_double_out  : out std_logic;
		--base_period_eighth_out  : out std_logic
		--base_period_custom_out  : out std_logic
	);
end entity clock_gen;

architecture clock_gen_arch of clock_gen is

	-- Since base_period is [u8.7] seconds, we can think of it as just
	-- an integer multiple of the smallest number it can represent: 2e-7.
	--   => # of clocks per unit base_period =  f_clk * 2^(-7)
	--					 = 50 MHz * 2^(-7)
	--					 = 390,625
	constant MIN_BASE_CLOCKS : unsigned(27 downto 0) := to_unsigned(SYSTEM_CLK_FREQUENCY / (2 ** 7), 28);

	signal base_count_max         : unsigned(26 downto 0); -- Max: 99,609,375 clock cycles @ 50 MHz for [u8.7] secs 
	signal base_half_count_max    : unsigned(25 downto 0); -- Max: 49,804,687
	signal base_quarter_count_max : unsigned(24 downto 0); -- Max: 24,902,343
	signal base_three_q_count_max : unsigned(26 downto 0); -- Max: 74,707,030
	signal base_double_count_max  : unsigned(27 downto 0); -- Max: 199,218,750
	signal base_eighth_count_max  : unsigned(23 downto 0); -- Max: 12,451,171
	--signal base_custom_count_max  : unsigned;

	-- Counter for each output period
	signal base_counter : unsigned(27 downto 0) := to_unsigned(0, base_count_max'length + 1); -- one extra bit for overflow

begin

	base_count_max         <= resize((base_period) * (MIN_BASE_CLOCKS) / 2, base_count_max'length); -- Max count is half the base period so we can toggle twice per period
	base_half_count_max    <= resize(shift_right(base_count_max, 1), base_half_count_max'length);	
	base_quarter_count_max <= resize(shift_right(base_count_max, 2), base_quarter_count_max'length);  -- Max count of base_2 multiples of base period are just shifts
	base_three_q_count_max <= resize(base_half_count_max, base_three_q_count_max'length) + resize(base_quarter_count_max, base_three_q_count_max'length);

	BASE_COUNTER_PROC : process(clk, rst) is

	begin

		if(rst = '1') then

			base_counter <= to_unsigned(0, base_counter'length);
	
		elsif(rising_edge(clk)) then
			
			if(base_counter >= base_count_max) then	
				base_counter    <= to_unsigned(0, base_counter'length);
				base_period_out <= not base_period_out;			 -- Toggle all outputs
				base_period_half_out <= not base_period_half_out;	
				base_period_quarter_out <= not base_period_quarter_out;
			else
				base_counter <= base_counter + 1;
			
				-- CHECK SUB COUNTER VALUES
				if(base_counter(25 downto 0) = base_half_count_max) then
					base_period_half_out <= not base_period_half_out;        -- Toggle outputs except base_period	
					base_period_quarter_out <= not base_period_quarter_out;
				end if;

				if(base_counter(24 downto 0) = base_quarter_count_max) then
					base_period_quarter_out <= not base_period_quarter_out;
				end if;

				if(base_counter(26 downto 0) = base_three_q_count_max) then
					base_period_quarter_out <= not base_period_quarter_out;
				end if;	

			end if;
	
		end if;
				

	end process;






end architecture;
