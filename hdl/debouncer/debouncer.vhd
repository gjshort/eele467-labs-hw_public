-- altera vhdl_input_version vhdl_2008

--------------------------------------
--
-- EELE 467 HW 8: Input debouncer
--
-- Griffin Short
--
--------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;

entity debouncer is
	generic (
		CLK_FREQUENCY : positive := 50_000_000;
		DEBOUNCE_TIME : time     := 100 ms
	);
	port (
		clk       : in  std_logic;
		rst       : in  std_logic;
		input     : in  std_logic;
		debounced : out std_logic
	);
end entity debouncer;

architecture debouncer_arch of debouncer is

	-- Timer that allows us to set the window in which input fluctuations will be ignored
	component timed_counter is
	generic (
		CLK_FREQUENCY : natural := 50_000_000;
		COUNT_TIME    : time
	);
	port (
		clk    : in  std_logic;
		enable : in  boolean;
		done   : out boolean
	);
	end component;
	
	signal debounce_timer_enable : boolean   := false;
	signal debounce_timer_done   : boolean   := false;
	signal last_value	     : std_logic := '0';	-- The value of the input on the previous clock edge
	signal detect_edge	     : std_logic := '0';	-- Detects if there has been a rising/falling edge on the input
	
	constant COUNT_TIME_COMPED : time := (DEBOUNCE_TIME - (4 sec / CLK_FREQUENCY)); -- Debounce time after sequenctial logic delay compensation (4 clock cycles)

begin

	detect_edge <= debounced xor last_value; -- '1' when current and last input are different (edge)

	debounce_timer : component timed_counter
			generic map (
				CLK_FREQUENCY => CLK_FREQUENCY,
			 	COUNT_TIME    => COUNT_TIME_COMPED
			)
			port map (
				clk    => clk,
				enable => debounce_timer_enable,
				done   => debounce_timer_done
			);
							
	
	DEBOUNCE : process(all) is
	
	begin

		if(rst = '1') then
			debounced <= '0';				-- Reset internal signals
			last_value  <= '0';
			debounce_timer_enable <= false;
		elsif(rising_edge(clk)) then		
			last_value <= debounced;			-- Update output and last state signals
			if(debounce_timer_enable = false) then
				if(detect_edge = '1') then
					debounce_timer_enable <= true; 	-- If rising/falling edge on input, enable timer
				else
					debounced <= input;	    	-- When timer is not counting, pass input value to ouptut
				end if;
			elsif((debounce_timer_enable = true) and (debounce_timer_done = true)) then
				debounce_timer_enable <= false;		-- When timer is done counting, disable the timer
			end if;		
		end if;

	end process;


end architecture debouncer_arch;
