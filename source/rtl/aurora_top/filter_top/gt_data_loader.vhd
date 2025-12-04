--------------------------------------------------------------------------
-- File        : gt_data_loader.vhd                              
-- Discription : GT Data Loader Code
-- Version     : 2025/07/20 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.07.20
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

entity gt_data_loader is 
	port
	(
		RESET			: in std_logic;
		MAIN_CLK		: in std_logic;
		PDW_TEST_EN		: in std_logic;
		GT_RXFIFO_FULL		: in std_logic;
		GT_RXFIFO_AFULL		: in std_logic;
		GT_RXFIFO_AEMPTY	: in std_logic;
		GT_RXFIFO_EMPTY		: in std_logic;
		GT_RXFIFO_DATA		: in std_logic_vector(127 downto 0);
		
		GT_RXFIFO_CLK		: out std_logic;
		GT_RXFIFO_OE		: out std_logic;
		FLT_1ST_START		: out std_logic;
		REAL_BAND_DATA		: out std_logic_vector(1 downto 0);
		REAL_STAT_DATA		: out std_logic_vector(3 downto 0);
		REAL_DIR_DATA		: out std_logic_vector(15 downto 0);
		REAL_FREQ_DATA		: out std_logic_vector(15 downto 0);
		REAL_PW_DATA		: out std_logic_vector(15 downto 0);
		REAL_TOA_DATA		: out std_logic_vector(31 downto 0);
		GT_RX_DATA		: out std_logic_vector(127 downto 0);
		REAL_PDW_DATA		: out std_logic_vector(127 downto 0)
	);
end gt_data_loader;
	
architecture gt_data_loader of gt_data_loader is
	
	type state_type is
	(
		S0,S1,S2,S3
	);
	signal state_s		: state_type;
	
	signal dv_s		: std_logic_vector(3 downto 0); 
	signal toa_s		: std_logic_vector(31 downto 0); 
	signal dir_s		: std_logic_vector(15 downto 0); 
	signal dir_sel_s	: std_logic_vector(3 downto 0); 
	signal freq_s		: std_logic_vector(15 downto 0); 
	signal pw_s		: std_logic_vector(15 downto 0); 
	signal pa_s		: std_logic_vector(7 downto 0); 
	signal pmop_s		: std_logic_vector(7 downto 0); 
	signal fmop_s		: std_logic_vector(7 downto 0); 
	signal band_s		: std_logic_vector(7 downto 0); 
	signal stat_s		: std_logic_vector(7 downto 0); 
	signal real_pdw_data_s	: std_logic_vector(127 downto 0); 
	signal align_pdw_data_s	: std_logic_vector(127 downto 0); 
	
begin
	
---------------------------------------------------------------------------
-- PDW Data loader From GT(Aurora)
-- GT_DATA_SEL
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if (RESET = '1') then
			state_s		<= S0;
			GT_RXFIFO_OE	<= '0';
			FLT_1ST_START	<= '0';
			real_pdw_data_s	<= (others => '0');
		elsif MAIN_CLK'event and MAIN_CLK = '1' then
			case state_s is
			when S0  => 
					if GT_RXFIFO_EMPTY = '0' then
						state_s		<= S1;
						GT_RXFIFO_OE	<= '1';
					else
						state_s		<= S0;
					end if;
					FLT_1ST_START	<= '0';
			when S1  =>
					state_s		<= S2; 
					GT_RXFIFO_OE	<= '0';
			when S2  =>
					state_s	<= S3; 
					real_pdw_data_s	<= GT_RXFIFO_DATA;
			when S3  =>
					state_s	<= S0; 
					FLT_1ST_START	<= '1';
			when others => null;
			end case;
		end if;
	end process;
	
	stat_s		<= x"0" & real_pdw_data_s(127 downto 124);
	pa_s		<= real_pdw_data_s(119 downto 112);
	pw_s		<= "000" & real_pdw_data_s(108 downto 96);
	dv_s		<= "000" & real_pdw_data_s(95);
	band_s		<= x"0" & "00" & real_pdw_data_s(93 downto 92);
	dir_sel_s	<= "00" & real_pdw_data_s(79 downto 78);
	dir_s		<= x"0" & "00" & real_pdw_data_s(73 downto 64);
	freq_s		<= "00" & real_pdw_data_s(61 downto 48);
	pmop_s		<= real_pdw_data_s(47 downto 40);
	fmop_s		<= real_pdw_data_s(39 downto 32);
	toa_s		<= real_pdw_data_s(31 downto 0);
	
	REAL_BAND_DATA	<= band_s(1 downto 0);
	REAL_STAT_DATA	<= stat_s(3 downto 0);
	REAL_DIR_DATA	<= dir_s;
	REAL_FREQ_DATA	<= freq_s;
	REAL_PW_DATA	<= pw_s;
	REAL_TOA_DATA	<= toa_s;
	
--	align_pdw_data_s	<= toa_s & dir_sel_s & dir_s & freq_s & pw_s &
--			    	   dv_s & pa_s & pmop_s & fmop_s & band_s & stat_s;
	align_pdw_data_s	<= toa_s & fmop_s & pmop_s & freq_s & dir_s &
				   dir_sel_s & band_s & dv_s & pw_s & pa_s & stat_s;
	
	GT_RXFIFO_CLK	<= MAIN_CLK;
	REAL_PDW_DATA	<= align_pdw_data_s when PDW_TEST_EN = '0' else real_pdw_data_s;
	GT_RX_DATA	<= real_pdw_data_s;
		
end gt_data_loader;
