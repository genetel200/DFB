--------------------------------------------------------------------------
-- File        : gt_ctrl_proc.vhd                              
-- Discription : GT Interface Control Code
-- Version     : 2025/07/10 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.07.10
--	   - Initial 
--
--
---------------------------------------------------------------------------
-- Designed by : Hyeong-Beom Ju(hbjoo@ceres-tech.co.kr)
-- Company     : Ceres Technology Inc.
---------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity gt_ctrl_proc is
	port
	(
		PWR_RESET	: in	std_logic;			-- Reset Input
		INIT_CLK	: in	std_logic;			-- 20MHZ Clock input
		GATHER_EN	: in	std_logic;
		GT_SW_RESET	: in	std_logic;
		GT_SW_LOOPBACK	: in	std_logic_vector(2 downto 0);

		POWER_DOWN	: out	std_logic;
		RESET		: out	std_logic;
		GT_RESET	: out	std_logic;
		FM_RESET	: out	std_logic;
		LOOPBACK	: out	std_logic_vector(2 downto 0);	-- GT Loopback Control Output

		HARD_ERR	: in	std_logic;
		SOFT_ERR	: in	std_logic;
		LANE_UP		: in	std_logic;
		CHANNEL_UP	: in	std_logic;

		HARD_ERR_O	: out	std_logic;
		SOFT_ERR_O	: out	std_logic;
		LANE_UP_O	: out	std_logic;
		CHANNEL_UP_O	: out	std_logic
	);
end gt_ctrl_proc;

architecture gt_ctrl_proc of gt_ctrl_proc is

	component reset_generator
	generic
	(
		DLY_VALUE  : std_logic_vector(19 downto 0) := x"04E20"	-- 1mS
	);
	port
	(
		MAIN_CLK	: in	std_logic;	-- Main Clock Input
		RESET_IN	: in	std_logic;	-- Input Reset Input
	
		RESET_OUT	: out	std_logic	-- Output Resetl output
	);
	end component;

	signal power_down_s	: std_logic;
	signal sw_rstin_s	: std_logic;
	signal reset_s		: std_logic;
	signal gt_reset_s	: std_logic;
	signal fm_reset_s	: std_logic;

begin

---------------------------------------------------------
-- Power Down Generator
---------------------------------------------------------
	power_down_block : reset_generator
	generic map
	(
		DLY_VALUE	=> x"04E20" 
	)
	port map
	(
		MAIN_CLK	=> INIT_CLK,
		RESET_IN	=> PWR_RESET,
	 
		RESET_OUT	=> power_down_s
	);

	POWER_DOWN <= power_down_s;

--------------------------------------------------------
-- Reset Generator
---------------------------------------------------------
	process(PWR_RESET,INIT_CLK)
	begin
		if PWR_RESET = '1' then
			sw_rstin_s	<= '1';
		elsif INIT_CLK'event and INIT_CLK = '1' then
			sw_rstin_s	<= GT_SW_RESET;
		end if;
	end process;

	reset_block : reset_generator
	generic map
	(
		DLY_VALUE	=> x"04E20" 	-- 1mS
	)
	port map
	(
		MAIN_CLK	=> INIT_CLK,
		RESET_IN	=> sw_rstin_s,
	 
		RESET_OUT	=> reset_s
	);

	RESET	<= reset_s;

---------------------------------------------------------
-- GT Reset Generator
---------------------------------------------------------
	gt_reset_block : reset_generator
	generic map
	(
		DLY_VALUE	=> x"04E20" 	-- 1mS
	)
	port map
	(
		MAIN_CLK	=> INIT_CLK,
		RESET_IN	=> reset_s,
	 
		RESET_OUT	=> gt_reset_s
	);
	
 	GT_RESET	<= gt_reset_s;

---------------------------------------------------------
-- Frame Controller Reset Generator
---------------------------------------------------------
	fm_reset_block : reset_generator
	generic map
	(
		DLY_VALUE	=> x"04E20" 	-- 1mS
	)
	port map
	(
		MAIN_CLK	=> INIT_CLK,
		RESET_IN	=> gt_reset_s,
	 
		RESET_OUT	=> fm_reset_s
	);
	
---------------------------------------------------------
-- GT Status
---------------------------------------------------------
	process(PWR_RESET,INIT_CLK)
	begin
		if PWR_RESET = '1' then
			HARD_ERR_O	<= '1';
			SOFT_ERR_O	<= '1';
			LANE_UP_O	<= '1';
			CHANNEL_UP_O	<= '1';
		elsif INIT_CLK'event and INIT_CLK = '1' then
			HARD_ERR_O	<= HARD_ERR;
			SOFT_ERR_O	<= SOFT_ERR;
			LANE_UP_O	<= LANE_UP;
			CHANNEL_UP_O	<= CHANNEL_UP;
		end if;
	end process;

---------------------------------------------------------
-- GT Control
---------------------------------------------------------
	process(PWR_RESET,INIT_CLK)
	begin
		if PWR_RESET = '1' then
			LOOPBACK	<= (others => '0');
		elsif INIT_CLK'event and INIT_CLK = '1' then
			LOOPBACK	<= GT_SW_LOOPBACK;
		end if;
	end process;

---------------------------------------------------------
-- Frame Reset Control
---------------------------------------------------------
	FM_RESET	<= fm_reset_s or (not GATHER_EN);

end gt_ctrl_proc;
