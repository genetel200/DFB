--------------------------------------------------------------------------
-- File        : timer_blk.vhd                              
-- Discription : Timer Code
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
use IEEE.std_logic_unsigned.all;

entity timer_blk is
	port
	(
		RESET		: in	std_logic;
		CLK_1MS		: in	std_logic;
		TIMER_START	: in	std_logic;
		TIMER_RESET	: in	std_logic;
		TIMER_VALUE	: in	std_logic_vector(31 downto 0);
		TIME_INT_CLR	: in	std_logic;

		TIME_INT	: out	std_logic
	);
end timer_blk;

architecture timer_blk of timer_blk is
 
	signal time_clk_s	: std_logic;
	signal timer_start_s	: std_logic;
	signal time_cnt_s	: std_logic_vector(31 downto 0);

begin

	process(RESET,TIMER_START,TIMER_RESET)
	begin
		if (RESET = '1') or (TIMER_RESET = '1') then
			timer_start_s	<= '0';
		elsif TIMER_START'event and TIMER_START = '1' then
			timer_start_s	<= '1';
		end if;
	end process; 

--------------------------------------------------------
--  PDW Timer 
--------------------------------------------------------
	process(RESET,CLK_1MS,time_clk_s,timer_start_s)
	begin
		if (RESET = '1') or (time_clk_s = '1') or (timer_start_s = '0') then
			time_cnt_s	<= (others => '0');
		elsif CLK_1MS'event and CLK_1MS = '1' then
			time_cnt_s	<= time_cnt_s + '1';
		end if;
	end process; 

	process(RESET,CLK_1MS)
	begin
		if (RESET = '1') then
			time_clk_s	<= '0';
		elsif CLK_1MS'event and CLK_1MS = '1' then
			if (time_cnt_s >= TIMER_VALUE) then
				time_clk_s	<= '1';
			else
				time_clk_s	<= '0';
			end if;
		end if;
	end process; 

	process(RESET,TIME_INT_CLR,time_clk_s)
	begin
		if RESET = '1' or TIME_INT_CLR = '1' then
			TIME_INT	<= '0';
		elsif time_clk_s'event and time_clk_s = '1' then
			TIME_INT	<= '1';
		end if;
	end process;

end timer_blk;
