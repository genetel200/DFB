--------------------------------------------------------------------------
-- File        : reset_top.vhd                              
-- Discription : Reset Top Code
-- Version     : 2025/06/20 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.06.20
--	   - Initial 
--
--
---------------------------------------------------------------------------
-- Designed by : Hyeong-Beom Ju(hbjoo@ceres-tech.co.kr)
-- Company     : Ceres Technology Inc.
---------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_arith.all;
use IEEE.std_logic_unsigned.all;

entity reset_top is 
	port
	(
		MAIN_CLK	: in	std_logic;	-- 40MHz
		SYS_RESETB	: in	std_logic;
		PLL_LOCKED	: in	std_logic;
		SW_RESET	: in	std_logic;
		PCIE_LOCAL_RST	: in	std_logic;
	
		PCIE_PRSTB	: out	std_logic;
		DDR_RESET	: out	std_logic;
		APP_RESET	: out	std_logic
	);
end reset_top;
	
architecture reset_top of reset_top is

	component reset_generator
	generic
	(
		DLY_VALUE	: std_logic_vector(19 downto 0) := x"04E20"	-- 1mS
	);
	port
	(
		MAIN_CLK	: in	std_logic;	-- Main Clock Input
		RESET_IN	: in	std_logic;	-- Input Reset Input
	
		RESET_OUT	: out	std_logic	-- Output Reset output
	);
	end component;
	
	signal rst_in_s		: std_logic;
	signal ddrrst_in_s	: std_logic;
	signal apprst_in_s	: std_logic;
	signal pcie_reset_s	: std_logic;
	signal ddr_reset_s	: std_logic;
	signal app_reset_s	: std_logic;
	signal sys_cnt_s	: std_logic_vector(19 downto 0);
	signal pwr_cnt_s	: std_logic_vector(15 downto 0);
	
begin

---------------------------------------------------------
-- PCIE Reset Output(1mS)
---------------------------------------------------------
	rst_in_s <= not (SYS_RESETB and PLL_LOCKED);

	pcie_reset_block : reset_generator
	generic map
	(
		DLY_VALUE	=> x"09C40"	-- 1mS
	)
	port map
	(
		MAIN_CLK	=> MAIN_CLK,
		RESET_IN	=> rst_in_s,
	
		RESET_OUT	=> pcie_reset_s
	);

	PCIE_PRSTB	<= not pcie_reset_s;

---------------------------------------------------------
-- DDR Reset Output(50uS after PCIe Reset)
---------------------------------------------------------
	ddrrst_in_s <= pcie_reset_s or SW_RESET;

	ddr_reset_block : reset_generator
	generic map
	(
		DLY_VALUE	=> x"001F4"	-- 50uS
	)
	port map
	(
		MAIN_CLK	=> MAIN_CLK,
		RESET_IN	=> ddrrst_in_s,
	
		RESET_OUT	=> ddr_reset_s
	);

	DDR_RESET	<= ddr_reset_s;

---------------------------------------------------------
-- Application Reset Output(50uS after DDR Reset)
---------------------------------------------------------
	apprst_in_s 	<= ddr_reset_s or PCIE_LOCAL_RST or SW_RESET;

	app_reset_block : reset_generator
	generic map
	(
		DLY_VALUE	=> x"001F4"	-- 50uS
	)
	port map
	(
		MAIN_CLK	=> MAIN_CLK,
		RESET_IN	=> apprst_in_s,
	
		RESET_OUT	=> app_reset_s
	);

	APP_RESET	<= app_reset_s;

end reset_top;
