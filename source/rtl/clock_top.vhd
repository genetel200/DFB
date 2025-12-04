--------------------------------------------------------------------------
-- File        : clock_top.vhd                              
-- Discription : Clock Top Code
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

entity clock_top is 
	port
	(
		SYS_CLK_P	: in	std_logic;
		SYS_CLK_N	: in	std_logic;

		CLK_100M	: out	std_logic;
		CLK_40M		: out	std_logic;
		CLK_1MS		: out	std_logic;
		PLL_LOCKED	: out	std_logic
	);
end clock_top;
	
architecture clock_top of clock_top is

	component main_clock_generator
	port
	(
		CLK_IN1_P	: in	std_logic;
		CLK_IN1_N	: in	std_logic;

		CLK_OUT1	: out	std_logic;
		CLK_OUT2	: out	std_logic;
		LOCKED		: out	std_logic
	);
	end component;
	
	signal clk_40m_s	: std_logic;
	signal pll_locked_s	: std_logic;
	signal clk1ms_clr_s	: std_logic;
	signal clk1ms_clk_s	: std_logic;
	signal clk1ms_cnt_s	: std_logic_vector(15 downto 0);
	
begin

	main_clock_block : main_clock_generator
	port map
	(
		CLK_IN1_P	=> SYS_CLK_P,
		CLK_IN1_N	=> SYS_CLK_N,

		CLK_OUT1	=> CLK_100M,
		CLK_OUT2	=> clk_40m_s,
		LOCKED		=> pll_locked_s 
	);

	CLK_40M		<= clk_40m_s;
	PLL_LOCKED	<= pll_locked_s;

---------------------------------------------------------
--  1mS Clock Generate
---------------------------------------------------------
	process(pll_locked_s,clk_40m_s,clk1ms_clr_s)
	begin
		if (pll_locked_s = '1') or (clk1ms_clr_s = '1') then
			clk1ms_cnt_s	<= (others => '0');
		elsif clk_40m_s'event and clk_40m_s = '1' then
			clk1ms_cnt_s	<= clk1ms_cnt_s + '1';
		end if;
	end process; 

	process(pll_locked_s,clk_40m_s)
	begin
		if (pll_locked_s = '1') then
			clk1ms_clr_s	<= '0';
		elsif clk_40m_s'event and clk_40m_s = '1' then
			if clk1ms_cnt_s >= x"4E20" then
				clk1ms_clr_s	<= '1';
			else
				clk1ms_clr_s	<= '0';
			end if;
		end if;
	end process; 

	process(pll_locked_s,clk1ms_clr_s)
	begin
		if (pll_locked_s = '1') then
			clk1ms_clk_s	<= '0';
		elsif clk1ms_clr_s'event and clk1ms_clr_s = '1' then
			clk1ms_clk_s	<= not clk1ms_clk_s;
		end if;
	end process; 

	CLK_1MS	<= clk1ms_clk_s;

end clock_top;
