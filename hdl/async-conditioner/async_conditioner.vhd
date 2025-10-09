-- altera vhdl_input_version vhdl_2008

----------------------------------------
--
-- EELE 467: HW 8 - Async Conditioner
--
-- Griffin Short
--
----------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity async_conditioner is
	generic (
		CLK_FREQUENCY : positive := 50_000_000;
		DEBOUNCE_TIME : time     := 100 ms
	);
	port (
		clk   : in  std_logic;
		rst   : in  std_logic;
		async : in  std_logic;
		sync  : out std_logic
	);
end entity async_conditioner;

architecture async_conditioner_arch of async_conditioner is

	component synchronizer is
		port (
		clk   : in std_logic;
		async : in std_logic;
		sync  : out std_logic
		);
	end component synchronizer;


	component debouncer is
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
	end component debouncer;
	

	component one_pulse is
		port(
			clk   : in  std_logic;
			rst   : in  std_logic;
			input : in  std_logic;
			pulse : out std_logic := '0'
		);
	end component one_pulse;

	signal synchro_to_debounce : std_logic := '0';
	signal debounce_to_pulse   : std_logic := '0';

begin

	--                  -----------          ------------          ---------
	--    ASYNC -----> |  SYNCHRO  | -----> |  DEBOUNCE  | -----> |  PULSE  | -----> SYNC
	--                  -----------          ------------          ---------


	SYNCHRO : component synchronizer
		port map (
			clk   => clk,
			async => async,
			sync  => synchro_to_debounce
		);

	
	DEBOUNCE : component debouncer
		generic map (
			CLK_FREQUENCY => CLK_FREQUENCY,
			DEBOUNCE_TIME => DEBOUNCE_TIME
		)
		port map (
			clk       => clk,
			rst       => rst,
			input     => synchro_to_debounce,
			debounced => debounce_to_pulse
		);
			

	PULSE : component one_pulse
		port map (
			clk   => clk,
			rst   => rst,
			input => debounce_to_pulse,
			pulse => sync
		);




end architecture async_conditioner_arch;
