-- altera vhdl_input_version vhdl_2008

-------------------------------------
--
-- EELE 467: HW 12 - PWM Controller
--
-- Griffin Short
--
-------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_controller is
	generic (
		CLK_PERIOD : time := 20 ns
	);
	port (
		clk        : in  std_logic;
		rst        : in  std_logic;
		-- PWM period in milliseconds
		period     : in  unsigned(17 downto 0); -- [u18.12]
		-- Duty cycle between [0 1]. Out of range 
		-- values are hard-limited
		duty_cycle : in  unsigned(20 downto 0); -- [u21.20]
		output 	   : out std_logic
	);
end entity pwm_controller;

architecture pwm_controller_arch of pwm_controller is
	
	signal PERIOD_CLK_COUNT : unsigned(23 downto 0); 
	signal clk_period_int   : unsigned(24 downto 0);
	signal period_clk_temp  : unsigned(35 downto 0);
	signal period_counter : unsigned(23 downto 0) := X"000000";
	signal DUTY_CLK_COUNT : unsigned(24 downto 0);
	signal duty_cnt_temp : unsigned(44 downto 0);

begin
	
	-- Our period input is in ms and CLK_PERIOD is in ns, so 
	-- we need the number of clock cycles in 1 ms times the
	-- given period. Since the period is also fixed point,
	-- we need to "shift the binary point back into place"
	-- by just discarding the fractional bits (lower 12) 
	-- after the resulting arithmetic operation.
	period_clk_temp  <= (1 ms / CLK_PERIOD) * period;
	PERIOD_CLK_COUNT <= period_clk_temp(35 downto 12);
	
	-- Get duty cycle by multiplying period clocks by 
	-- a normalized percentage (0:1). Again, discard
	-- the fractional bits present after the multiplication.
	duty_cnt_temp    <= PERIOD_CLK_COUNT * duty_cycle;
	DUTY_CLK_COUNT   <= duty_cnt_temp(44 downto 20);
	
	PWM_COUNTER : process(all) is

	begin

		if (rst = '1') then
			period_counter <= X"000000";
			output <= '0';
		elsif (rising_edge(clk)) then
			-- End of period
			if (period_counter = PERIOD_CLK_COUNT) then 
				period_counter <= X"000000";
				if(DUTY_CLK_COUNT = X"0000000") then
					output <= '0';
				else 
					output <= '1';
				end if;
	
			-- End of duty cycle
			elsif (period_counter = DUTY_CLK_COUNT) and (PERIOD_CLK_COUNT /= DUTY_CLK_COUNT) then
				output <= '0';
				period_counter <= period_counter + 1;

			-- Just increment counter
			else
				output <= output;
				period_counter <= period_counter + 1;
			end if;

		end if;











	end process;


end architecture pwm_controller_arch;
