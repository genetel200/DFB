-------------------------------------------------------------------------
-- File        : test_pattern_gen.vhd                              
-- Discription : Test Pattern Generator Code
-- Version     : 2025/07/10 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.07.10
--	   - Initial 
--
--
--
---------------------------------------------------------------------------
-- Designed by : Hyeong-Beom Ju(hbjoo@ceres-tech.co.kr)
-- Company     : Ceres Technology Inc.
---------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_unsigned.all;
use IEEE.std_logic_arith.all;

entity test_pattern_gen is
	port
	(
		RESET		: in	std_logic;
		MAIN_CLK	: in	std_logic;
		GT_TX_START	: in	std_logic;
		FM_TXFIFO_AFULL	: in	std_logic;
		FM_TXFIFO_EMPTY	: in	std_logic;

		FM_TXFIFO_WE	: out	std_logic;
		FM_TXFIFO_DATA	: out	std_logic_vector(127 downto 0)
	);
end test_pattern_gen;

architecture test_pattern_gen of test_pattern_gen is

	type state_type is 
	(
		S0,S1,S2
	);
	signal state_s     	: state_type;

	signal txfifo_we_s	: std_logic;
	signal data_cnt0_s	: std_logic_vector(15 downto 0);	
	signal data_cnt1_s	: std_logic_vector(15 downto 0);	
	signal data_cnt2_s	: std_logic_vector(15 downto 0);	
	signal data_cnt3_s	: std_logic_vector(15 downto 0);	
	signal data_cnt4_s	: std_logic_vector(15 downto 0);	
	signal data_cnt5_s	: std_logic_vector(15 downto 0);	
	signal data_cnt6_s	: std_logic_vector(15 downto 0);	
	signal data_cnt7_s	: std_logic_vector(15 downto 0);	

begin

---------------------------------------------------------------------------
-- Test Pattern Generator
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			txfifo_we_s	<= '0';
			data_cnt0_s	<= x"0000";
			data_cnt1_s	<= x"0002";
			data_cnt2_s	<= x"0004";
			data_cnt3_s	<= x"0006";
			data_cnt4_s	<= x"0008";
			data_cnt5_s	<= x"000A";
			data_cnt6_s	<= x"000C";
			data_cnt7_s	<= x"000E";
			state_s		<= S0;
		elsif MAIN_CLK'event and MAIN_CLK = '1' then
			case state_s is
			when S0 =>
					if GT_TX_START = '1'then
						if FM_TXFIFO_AFULL = '0' then
							state_s	<= S1;
						else
							state_s	<= S0;
						end if;
					else
						data_cnt0_s	<= x"0000";
						data_cnt1_s	<= x"0002";
						data_cnt2_s	<= x"0004";
						data_cnt3_s	<= x"0006";
						data_cnt4_s	<= x"0008";
						data_cnt5_s	<= x"000A";
						data_cnt6_s	<= x"000C";
						data_cnt7_s	<= x"000E";
						state_s		<= S0;
					end if;
			when S1 =>
					txfifo_we_s	<= '1';
					state_s		<= S2;
			when S2 =>
					txfifo_we_s	<= '0';
					data_cnt0_s	<= data_cnt0_s + 1;
					data_cnt1_s	<= data_cnt1_s + 1;
					data_cnt2_s	<= data_cnt2_s + 1;
					data_cnt3_s	<= data_cnt3_s + 1;
					data_cnt4_s	<= data_cnt4_s + 1;
					data_cnt5_s	<= data_cnt5_s + 1;
					data_cnt6_s	<= data_cnt6_s + 1;
					data_cnt7_s	<= data_cnt7_s + 1;
					state_s  	<= S0;
			when others  => null; 
			end case;
		end if;
	end process;

	FM_TXFIFO_WE	<= txfifo_we_s;
	FM_TXFIFO_DATA	<= data_cnt7_s & data_cnt6_s & data_cnt5_s & data_cnt4_s &
			   data_cnt3_s & data_cnt2_s & data_cnt1_s & data_cnt0_s;

end test_pattern_gen;
