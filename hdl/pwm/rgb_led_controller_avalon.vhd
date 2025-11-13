------------------------------------------------------------
--
-- EELE 467: HW 13 - RGB LED Controller Avalon Bus Wrapper
--
-- Griffin Short
--
------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rgb_led_controller_avalon is
	port (
		clk : in std_logic;
		rst : in std_logic;
		
		-- avalon memory-mapped slave interface
		avs_read 	: in  std_logic;
		avs_write 	: in  std_logic;
		avs_address 	: in  std_logic_vector(1 downto 0); -- num of registers
		avs_readdata 	: out std_logic_vector(31 downto 0);
		avs_writedata 	: in  std_logic_vector(31 downto 0);

		-- external I/O; export to top level
		red_channel   : out std_logic;
		green_channel : out std_logic;
		blue_channel  : out std_logic
	);
end entity rgb_led_controller_avalon;

architecture rgb_led_controller_avalon_arch of rgb_led_controller_avalon is
	
	component pwm_controller is
		generic (
			CLK_PERIOD : time := 20 ns
		);
		port (
			clk        : in  std_logic;
			rst        : in  std_logic;
			-- PWM period in milliseconds
			period     : in  unsigned(17 downto 0); -- [u18.12]
			-- Duty cycle between [0 1]. Out of range 
			-- values are hard-limited
			duty_cycle : in  unsigned(20 downto 0); -- [u21.20]
			output 	   : out std_logic
		);
	end component pwm_controller;


	-- MEMORY MAPPED REGISTERS --
	signal red_duty_cycle_mmr   : std_logic_vector(31 downto 0) := x"00000000";	
	signal green_duty_cycle_mmr : std_logic_vector(31 downto 0) := x"00000000";
	signal blue_duty_cycle_mmr  : std_logic_vector(31 downto 0) := x"00000000";
	signal period_mmr	    : std_logic_vector(31 downto 0) := x"00000001"; -- Nonzero just to avoid issues

	-- REGISTER TO FABRIC CONVERSION SIGNALS (may be optimized out, but don't care) --
	signal red_duty_cycle_int   : unsigned(20 downto 0); -- [u21.20]
	signal green_duty_cycle_int : unsigned(20 downto 0);	
	signal blue_duty_cycle_int  : unsigned(20 downto 0);
	signal period_int	    : unsigned(17 downto 0); -- [u18.12]

begin
	
	red_duty_cycle_int   <= unsigned(red_duty_cycle_mmr(20 downto 0));	
	green_duty_cycle_int <= unsigned(green_duty_cycle_mmr(20 downto 0));
	blue_duty_cycle_int  <= unsigned(blue_duty_cycle_mmr(20 downto 0));
	period_int	     <= unsigned(period_mmr(17 downto 0));

	-- PWM CONTROLLERS --
	RED_PWM : component pwm_controller
		port map (
			clk        => clk,
			rst        => rst,
			period     => period_int,
			duty_cycle => red_duty_cycle_int,
			output     => red_channel
		);	
	
	GREEN_PWM : component pwm_controller
		port map (
			clk        => clk,
			rst        => rst,
			period     => period_int,
			duty_cycle => green_duty_cycle_int,
			output     => green_channel
		);	
	
	BLUE_PWM : component pwm_controller
		port map (
			clk        => clk,
			rst        => rst,
			period     => period_int,
			duty_cycle => blue_duty_cycle_int,
			output     => blue_channel
		);	


	-- SPECIFIED REGISTER WILL OUTPUT ITS CONTENTS TO AVALON BUS --	
	avalon_reg_read : process(clk, avs_read) is

	begin

		if(rising_edge(clk) and avs_read = '1') then 
			case(avs_address) is
				when "00"   => avs_readdata <= red_duty_cycle_mmr;
				when "01"   => avs_readdata <= green_duty_cycle_mmr;
				when "10"   => avs_readdata <= blue_duty_cycle_mmr;
				when "11"   => avs_readdata <= period_mmr;
				when others => avs_readdata <= x"00000000";
			end case;
		end if;
	

	end process;


	-- SPECIFIED REGISTER WILL BE WRITTEN TO WITH CONTENTS OF AVALON BUS --
	avalon_reg_write : process(clk, rst, avs_write) is

	begin
		if(rst = '1') then
			red_duty_cycle_mmr    <= x"00000000";
			green_duty_cycle_mmr  <= x"00000000";
			blue_duty_cycle_mmr   <= x"00000000";
			period_mmr	      <= x"00000001";
		elsif(rising_edge(clk) and avs_write = '1') then
			case(avs_address) is
				when "00"   => red_duty_cycle_mmr   <= avs_writedata;
				when "01"   => green_duty_cycle_mmr <= avs_writedata;
				when "10"   => blue_duty_cycle_mmr  <= avs_writedata;
				when "11"   => period_mmr	    <= avs_writedata; 
				when others => null;
			end case;
		end if;
	end process;



end architecture rgb_led_controller_avalon_arch;
