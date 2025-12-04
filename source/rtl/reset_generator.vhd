--------------------------------------------------------------------------
-- File        : reset_generator.vhd                              
-- Discription : Reset Generator Code
-- Version     : 2024/03/20 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2024.03.20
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

entity reset_generator is 
	generic
	(
		DLY_VALUE  : std_logic_vector(19 downto 0) := x"04E20"	-- 1mS
	);
	port
	(
		MAIN_CLK	: in	std_logic;	-- Main Clock Input
		RESET_IN	: in	std_logic;	-- Input Reset Input
	
		RESET_OUT	: out	std_logic	-- Output Reset output
	);
end reset_generator;
	
architecture reset_generator of reset_generator is
	
	signal rst_clk_s	: std_logic;
	signal int_rst_s	: std_logic;
	signal cnt_s		: std_logic_vector(19 downto 0);
begin
	
---------------------------------------------------------
-- Reset Counter
---------------------------------------------------------
	process(RESET_IN,MAIN_CLK)
	begin
		if (RESET_IN = '1') then
			cnt_s <= (others => '0');
		elsif MAIN_CLK'event and MAIN_CLK = '1' then
			cnt_s <= cnt_s + '1';
		end if;		
	end process;
	
---------------------------------------------------------
-- Reset Output Process
---------------------------------------------------------
	process(RESET_IN,MAIN_CLK)
	begin
		if RESET_IN = '1' then
			rst_clk_s <= '0';
		elsif MAIN_CLK'event and MAIN_CLK = '1' then 
			if cnt_s >= DLY_VALUE then
				rst_clk_s <= '1';
			else
				rst_clk_s <= '0';
			end if;
		end if;
	end process;
	
	process(RESET_IN,rst_clk_s)
	begin
		if RESET_IN = '1' then
			int_rst_s <= '1';
		elsif rst_clk_s'event and rst_clk_s = '1' then 
			int_rst_s <= '0';
		end if;
	end process;
	
	RESET_OUT <= int_rst_s;
	
end reset_generator;
