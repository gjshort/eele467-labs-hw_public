library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vending_machine is
	port (
	clk : in std_logic;
	rst : in std_logic;
	nickel : in std_logic;
	dime : in std_logic;
	dispense : out std_logic;
	amount : out natural range 0 to 15
	);
end entity vending_machine;

architecture vending_machine_arch of vending_machine is

begin

end architecture vending_machine_arch;
