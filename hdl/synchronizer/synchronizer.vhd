-- altera vhdl_input_version vhdl_2008

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

----------------------------------------------
--
-- Synchronizes an asynchronous input signal
-- using a dual D-Flip-Flop buffer stage.
--
-- Griffin Short
--
----------------------------------------------

entity synchronizer is
	port (
	clk : in std_logic;
	async : in std_logic;
	sync : out std_logic
	);
end entity synchronizer;

architecture synchronizer_arch of synchronizer is

	signal Q1 : std_logic := '0';

	begin
	
	SYNC_PROC : process(clk) is
	
		begin
		
			if(rising_edge(clk)) then
			
				Q1 <= async; -- Assign async signal to first DFF output
				sync <= Q1;  -- Assign first DFF output to second DFF output
			
			end if;
	
	end process;

end architecture;