----------------------------------------
--
-- EELE 467: HW 8 - One_Pulse Testbench
--
-- Griffin Short
--
---------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity one_pulse_tb is
end entity;

architecture one_pulse_tb_arch of one_pulse_tb is

	constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);


	component one_pulse is
		port(
			clk   : in  std_logic;
			rst   : in  std_logic;
			input : in  std_logic;
			pulse : out std_logic := '0'
		);
	end component one_pulse;

begin

	DUT : component one_pulse 
		port map (
			clk => clk_tb,
			rst => rst_tb,
			input => input_tb,
			pulse => pulse_tb
		);


end architecture one_pulse_tb_arch;
