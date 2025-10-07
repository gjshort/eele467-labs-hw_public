-- altera vhdl_input_version vhdl_2008

--------------------------------
--
-- EELE 467: HW 8 - One Pulse
--
-- Griffin Short
--
--------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity one_pulse is
	port(
		clk   : in  std_logic;
		rst   : in  std_logic;
		input : in  std_logic;
		pulse : out std_logic := '0'
	);
end entity one_pulse;

architecture one_pulse_arch of one_pulse is

	signal last_value  : std_logic := '0';
	signal curr_value  : std_logic := '0';

begin

	pulse <= ((not last_value) and curr_value); -- single pulse on rising edge of input

	ONE_PULSE : process(clk, rst) is

	begin

		if(rst = '1') then
			curr_value <= '0';
			last_value <= '0';
		elsif(rising_edge(clk)) then
			last_value <= curr_value;	-- Update DFFs
			curr_value <= input;	
		end if;

	end process;

end architecture one_pulse_arch;
