----------------------------------------------
--
-- EELE 467: Lab 4 - LED Output FSM Testbench
--
-- Griffin Short
--
----------------------------------------------


entity led_output_fsm_tb is
end entity;

architecture led_output_fsm_tb_arch of led_output_fsm_tb is

	component led_output_fsm is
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
	end component led_output_fsm;

begin

end architecture;
