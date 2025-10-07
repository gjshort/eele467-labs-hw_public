-- altera vhdl_input_version vhdl_2008

--------------------------------------------
--
-- EELE 467: Lab 4 - LED Output FSM
--
-- Griffin Short
--
-- Finite state machine that controls LED
-- output for the LED_patterns system.
--
--------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_output_fsm is
	generic (
		SYSTEM_CLK_FREQUENCY : natural := 50_000_000
	);
	port (
		clk 		: in  std_logic;
		rst 		: in  std_logic;
		push_button 	: in  std_logic;
		switches 	: in  std_logic_vector(3 downto 0);
		hps_led_control : in  boolean;
		led_reg 	: in  std_logic_vector(7 downto 0);
		base_period_sig : in  std_logic;
		pattern_0	: in  std_logic_vector(6 downto 0);	
		pattern_1	: in  std_logic_vector(6 downto 0);	
		pattern_2	: in  std_logic_vector(6 downto 0);
		pattern_3	: in  std_logic_vector(6 downto 0);
		pattern_4	: in  std_logic_vector(6 downto 0);
		led 		: out std_logic_vector(7 downto 0)
	);
end entity led_output_fsm;

architecture led_output_fsm_arch of led_output_fsm is
	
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

	constant one_sec_count_time : time := 1 sec;
	signal one_sec_tim_enable : boolean := false;
	signal one_sec_tim_done  : boolean := false;

	type state is (PAT_0, PAT_1, PAT_2, PAT_3, PAT_4, SW_DISPLAY, HPS_CTRL);

	signal current_state : state := PAT_0;
	signal next_state    : state := PAT_0;
	signal last_pattern  : state := PAT_0;
	
begin

	-- One second timer to display switches during pattern transition
	ONE_SEC_TIM : component timed_counter
		generic map (
			CLK_FREQUENCY => SYSTEM_CLK_FREQUENCY,
			COUNT_TIME    => one_sec_count_time
		)
		port map (
			clk    => clk,
			enable => one_sec_tim_enable,
			done   => one_sec_tim_done
		);


	------------------------------------------------

	STATE_TRANSITION : process(clk, rst) is

	begin

		if(rst = '1') then
			current_state <= PAT_0;
		elsif(rising_edge(clk)) then
			current_state <= next_state;
		end if;

	end process;

	------------------------------------------------

	NEXT_STATE_LOGIC : process(all) is

	begin

		if(current_state = PAT_0) then
			one_sec_tim_enable <= false;
			if(push_button = '1') then
				next_state <= SW_DISPLAY; -- Display switches
			elsif(hps_led_control = true) then
				next_state <= HPS_CTRL;   -- HPS Control of LEDs
			else
				next_state <= PAT_0;	  -- Keep state
			end if;
		
		elsif(current_state = PAT_1) then
			one_sec_tim_enable <= false;
			if(push_button = '1') then
				next_state <= SW_DISPLAY; -- Display switches
			elsif(hps_led_control = true) then
				next_state <= HPS_CTRL;   -- HPS Control of LEDs
			else
				next_state <= PAT_1;	  -- Keep state
			end if;
			
		elsif(current_state = PAT_2) then
			one_sec_tim_enable <= false;
			if(push_button = '1') then
				next_state <= SW_DISPLAY; -- Display switches
			elsif(hps_led_control = true) then
				next_state <= HPS_CTRL;   -- HPS Control of LEDs
			else
				next_state <= PAT_2;	  -- Keep state
			end if;
			
		elsif(current_state = PAT_3) then
			one_sec_tim_enable <= false;	
			if(push_button = '1') then
				next_state <= SW_DISPLAY; -- Display switches
			elsif(hps_led_control = true) then
				next_state <= HPS_CTRL;   -- HPS Control of LEDs
			else
				next_state <= PAT_3;	  -- Keep state
			end if;

		elsif(current_state = PAT_4) then	
			one_sec_tim_enable <= false;
			if(push_button = '1') then
				next_state <= SW_DISPLAY; -- Display switches
			elsif(hps_led_control = true) then
				next_state <= HPS_CTRL;   -- HPS Control of LEDs
			else
				next_state <= PAT_4;	  -- Keep state
			end if;

		elsif(current_state = SW_DISPLAY) then	
			if(one_sec_tim_done = true) then
				one_sec_tim_enable <= false;
				if(switches = "0000") then
					next_state <= PAT_0;
				elsif(switches = "0001") then
					next_state <= PAT_1;      -- Go to proper led pattern state
				elsif(switches = "0010") then
					next_state <= PAT_2;
				elsif(switches = "0011") then
					next_state <= PAT_3;
				elsif(switches = "0100") then
					next_state <= PAT_4;
				else
					next_state <= last_pattern; -- Invalid switch state, go back to last pattern
				end if;
			elsif(one_sec_tim_enable = false) then
				one_sec_tim_enable <= true;    	    -- Enable timer
				next_state <= SW_DISPLAY;
			else
				one_sec_tim_enable <= true;
				next_state <= SW_DISPLAY; 	    -- Wait for timer
			end if;	

		elsif(current_state = HPS_CTRL) then
			one_sec_tim_enable <= false;
			if(hps_led_control = false) then
				next_state <= PAT_0;	  -- Back to FSM control
			else 
				next_state <= HPS_CTRL; -- Keep State
			end if;
		else
			one_sec_tim_enable <= false;
			next_state <= PAT_0;		  -- Catch all	
	
		end if;

	end process;

	------------------------------------------------

	OUTPUT_LOGIC : process(all) is

	begin

		if(current_state = PAT_0) then
			led(6 downto 0) <= pattern_0;
			led(7) 		<= base_period_sig;
			last_pattern <= PAT_0;
		elsif(current_state = PAT_1) then
			led(6 downto 0) <= pattern_1;
			led(7) 		<= base_period_sig;
			last_pattern <= PAT_1;
		elsif(current_state = PAT_2) then
			led(6 downto 0) <= pattern_2; -- Display respective pattern
			led(7) 		<= base_period_sig;
			last_pattern <= PAT_2;
		elsif(current_state = PAT_3) then
			led(6 downto 0) <= pattern_3;
			led(7) 		<= base_period_sig;
			last_pattern <= PAT_3;
		elsif(current_state = PAT_4) then
			led(6 downto 0) <= pattern_4;
			led(7) 		<= base_period_sig;
			last_pattern <= PAT_4;
		elsif(current_state = SW_DISPLAY) then
			led(3 downto 0) <= switches;
			led(7 downto 4) <= "0000";	    -- Display switch values
			last_pattern <= last_pattern;
		elsif(current_state = HPS_CTRL) then
			led <= led_reg;			    -- LEDs set by led_reg
			last_pattern <= PAT_0;
		else
			led(6 downto 0) <= pattern_0;	    -- Catch all
			led(7) 		<= base_period_sig;
			last_pattern <= PAT_0;
		end if;

--		case current_state is
--				when PAT_0 | PAT_1 | PAT_2 | PAT_3 | PAT_4 => last_pattern <= current_state;
--				when others => last_pattern <= last_pattern;
--		end case;
		
	end process;

	------------------------------------------------



end architecture led_output_fsm_arch;
