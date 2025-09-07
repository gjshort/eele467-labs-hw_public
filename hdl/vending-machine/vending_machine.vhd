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

	type STATE is (CENTS_ZERO, CENTS_FIVE, CENTS_TEN, CENTS_FIFT);

	signal current_state : STATE := CENTS_ZERO;
	signal next_state : STATE := CENTS_ZERO;

begin

	-----------------------------------------------------------

	STATE_TRANSITION : process(clk, rst) is

	begin

		if(rst = '1') then
			current_state <= CENTS_ZERO;
		elsif(rising_edge(clk)) then
			current_state <= next_state;
		end if;

	end process;

	-----------------------------------------------------------
	
	NEXT_STATE_LOGIC : process(current_state, nickel, dime) is

	begin

		next_state <= CENTS_FIVE when ((current_state = CENTS_ZERO) and (nickel = '1') and (dime = '0')) else
			      CENTS_TEN  when ((current_state = CENTS_ZERO) and                    (dime = '1')) else
			      CENTS_TEN  when ((current_state = CENTS_FIVE) and (nickel = '1') and (dime = '0')) else
			      CENTS_FIFT when ((current_state = CENTS_FIVE) and                    (dime = '1')) else
			      CENTS_FIFT when ((current_state = CENTS_TEN)  and ((nickel = '1') or (dime = '1'))) else
			      CENTS_ZERO when (current_state = CENTS_FIFT) else
			      current_state;
	
	end process;

	-----------------------------------------------------------

	OUTPUT_LOGIC : process(current_state) is

	begin

		dispense <= '1' when (current_state = CENTS_FIFT) else
			    '0';

		amount <= 0  when (current_state = CENTS_ZERO) else
			  5  when (current_state = CENTS_FIVE) else
			  10 when (current_state = CENTS_TEN)  else
			  15 when (current_state = CENTS_FIFT) else
			  0;

	end process;

	-----------------------------------------------------------

end architecture vending_machine_arch;
