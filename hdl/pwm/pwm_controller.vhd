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

	-- A [u18.12] ms period is equivalent to an integer multiple of
	-- about 244 ns. Given a clock period of 20 ns, round to 240 ns.
	-- Therefore the period of the PWM is an integer multiple of 
	-- 12 system clock periods. The range of these integers for
	-- [u18.12] is 0 to 262,143, which yields a final clock period
	-- count range of 0 to 3,145,716.
	constant MIN_CLKS_PER_PERIOD : unsigned(3 downto 0) := "1100";
	signal PERIOD_CLK_COUNT : unsigned(23 downto 0); 
	signal period_counter : unsigned(23 downto 0) := X"000000";
	signal DUTY_CLK_COUNT : unsigned(24 downto 0);
	signal duty_cnt_temp : unsigned(44 downto 0);

begin
	
	PERIOD_CLK_COUNT <= resize(period * MIN_CLKS_PER_PERIOD, 24); 
	
	-- duty_cnt_temp has type [u45.20]. Only take integer bits since we just want
	-- to count clock cycles
	duty_cnt_temp    <= resize(period * MIN_CLKS_PER_PERIOD, 24) * duty_cycle;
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
