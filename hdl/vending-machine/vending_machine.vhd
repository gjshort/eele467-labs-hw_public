-----------------------------------------
--
-- EELE 467 HW-5. Vending Machine FSM
--
-- Griffin Short
--
-----------------------------------------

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

	type STATE is (CENTS_ZERO, CENTS_FIVE, CENTS_TEN, CENTS_FIFTEEN);

	signal current_state : STATE := CENTS_ZERO;
	signal next_state : STATE := CENTS_ZERO;

begin

	STATE_TRANSITION : process(clk, rst) is

	begin

		if(rst = '1') then
			current_state <= CENTS_ZERO;
			next_state <= CENTS_ZERO;
		elsif(rising_edge(clk)) then
			current_state <= next_state;
		end if;

	end process;

	-----------------------------------------------------------


end architecture vending_machine_arch;
