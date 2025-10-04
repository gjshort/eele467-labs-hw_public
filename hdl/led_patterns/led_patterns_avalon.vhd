-----------------------------------------------------
--
-- EELE 467: Lab 6 - LED Patterns Avalon Bus Wrapper
--
-- Griffin Short
--
-----------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity led_patterns_avalon is
	port (
		clk : in std_logic;
		rst : in std_logic;
		
		-- avalon memory-mapped slave interface
		avs_read : in std_logic;
		avs_write : in std_logic;
		avs_address : in std_logic_vector(1 downto 0);
		avs_readdata : out std_logic_vector(31 downto 0);
		avs_writedata : in std_logic_vector(31 downto 0);

		-- external I/O; export to top level
		push_button : in std_logic;
		switches : in std_logic_vector(3 downto 0);
		led : out std_logic_vector(7 downto 0)
);
end entity led_patterns_avalon;

architecture led_patterns_avalon_arch of led_patterns_avalon is

begin



end architecture led_patterns_avalon_arch;
