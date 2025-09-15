--------------------------------------
--
-- EELE 467 HW 8: Input debouncer
--
-- Griffin Short
--
--------------------------------------

library ieee.
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity debouncer is
	generic (
		CLK_FREQUENCY : positive := 50_000_000;
		DEBOUNCE_TIME : time     := 100 ms;
	);
	port (
		clk       : in  std_logic;
		rst       : in  std_logic;
		input     : in  std_logic;
		debounced : out std_logic
	);
end entity debouncer;

architecture debouncer_arch of debouncer is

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
	signal Q1		     : std_logic := '0';
	signal Q2		     : std_logic := '0';
	signal detect_edge	     : std_logic := '0';

begin

	detect_edge <= Q1 xor Q2; -- '1' when current and last input are different (edge)

	debounce_timer : component timed_counter
			generic map (
				CLK_FREQUENCY => CLK_FREQUENCY,
			 	COUNT_TIME    => DEBOUNCE_TIME
			)
			port map (
				clk    => clk,
				enable => debounce_timer_enable,
				done   => debounce_timer_done
			);
							
	
	DEBOUNCE : process(clk, rst, debounce_timer_done) is
	
	begin

		if(rst = '1') then
			debounced <= '0';
		elsif(rising_edge(clk)) then		
			
		end if;

	end process;





end architecture debouncer_arch;
