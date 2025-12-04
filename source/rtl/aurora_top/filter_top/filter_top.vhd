--------------------------------------------------------------------------
-- File       : filter_top.vhd                              
-- Discription: Filter Top Code
-- Version    : 2025/07/10 - Rev. 1.0
--
-- Code Revision History: 
--
--	1. V1.0	- 2025.07.10
--	   - Initial 
--
--
---------------------------------------------------------------------------
-- Designed by: Hyeong-Beom Ju(hbjoo@ceres-tech.co.kr)
-- Company    : Ceres Technology Inc.
---------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_arith.all;
use IEEE.std_logic_unsigned.all;

entity filter_top is 
	port
	(
		RESET			: in	std_logic;
		MAIN_CLK		: in	std_logic;
		ALIGN_FIFO_CLK		: in	std_logic;
		ALIGN_FIFO_OE		: in	std_logic;
		GATHER_EN		: in	std_logic;
		FLT_1ST_START		: in	std_logic;
		REAL_BAND_DATA		: in	std_logic_vector(1 downto 0);
		REAL_STAT_DATA		: in	std_logic_vector(3 downto 0);
		REAL_DIR_DATA		: in	std_logic_vector(15 downto 0);
		REAL_FREQ_DATA		: in	std_logic_vector(15 downto 0);
		REAL_PW_DATA		: in	std_logic_vector(15 downto 0);
		REAL_PDW_DATA		: in	std_logic_vector(127 downto 0);
		
		ALIGN_FIFO_FULL		: out	std_logic;
		ALIGN_FIFO_AFULL	: out	std_logic;
		ALIGN_FIFO_AEMPTY	: out	std_logic;
		ALIGN_FIFO_EMPTY	: out	std_logic;
		ALIGN_FIFO_DATA		: out	std_logic_vector(127 downto 0)
	);
end filter_top;
	
architecture filter_top of filter_top is
	
	component afifo_128x128
	port
	(
		WR_CLK		: in	std_logic;
		RD_CLK		: in	std_logic;
		RST		: in	std_logic;
		WR_EN		: in	std_logic;
		RD_EN		: in	std_logic;
		DIN		: in	std_logic_vector(127 DOWNTO 0);
		
		DOUT		: out	std_logic_vector(127 DOWNTO 0);
		ALMOST_FULL	: out	std_logic;
		ALMOST_EMPTY	: out	std_logic;
		FULL		: out	std_logic;
		EMPTY		: out	std_logic
	);
	end component;
	
	type state_type is
	(
		S0,S1,S2,S3
	);
	signal state_s			: state_type;
	
	signal flt_start_s		: std_logic;
	signal flt_end_s		: std_logic;
	signal alignfifo_we_s		: std_logic;
	signal alignfifo_data_s		: std_logic_vector(127 downto 0);
	signal alignfifo_dout_s		: std_logic_vector(127 downto 0);
	signal alignfifo_empty_s	: std_logic;
	signal alignfifo_aempty_s	: std_logic;
	signal alignfifo_afull_s	: std_logic;
	signal alignfifo_full_s		: std_logic;
	
--	component ila_1
--	port
--	(
--	   clk : in std_logic;
--	   probe0 : in std_logic_vector(0 to 0);
--	   probe1 : in std_logic_vector(0 to 0);
--	   probe2 : in std_logic_vector(0 to 0);
--	   probe3 : in std_logic_vector(127 downto 0);
--	   probe4 : in std_logic_vector(0 to 0);
--	   probe5 : in std_logic_vector(127 downto 0);
--	   probe6 : in std_logic_vector(0 to 0);
--	   probe7 : in std_logic_vector(0 to 0);
--	   probe8 : in std_logic_vector(0 to 0);
--	   probe9 : in std_logic_vector(0 to 0)
--	   );
--	 end component;
--	
--	   signal probe0 : std_logic_vector(0 to 0);
--	   signal probe1 : std_logic_vector(0 to 0);
--	   signal probe2 : std_logic_vector(0 to 0);
--	   signal probe3 : std_logic_vector(127 downto 0);
--	   signal probe4 : std_logic_vector(0 to 0);
--	   signal probe5 : std_logic_vector(127 downto 0);
--	   signal probe6 : std_logic_vector(0 to 0);
--	   signal probe7 : std_logic_vector(0 to 0);
--	   signal probe8 : std_logic_vector(0 to 0);
--	   signal probe9 : std_logic_vector(0 to 0);

begin
	
--	probe0(0) <= 	alignfifo_we_s;
--	probe1(0) <= 	flt_start_s;
--	probe2(0) <= 	alignfifo_we_s;
--	probe3 	<= 	alignfifo_data_s;
--	probe4(0) <= 	ALIGN_FIFO_OE;
--	probe5 	<= 	alignfifo_dout_s;
--	probe6(0) <= 	alignfifo_full_s;
--	probe7(0) <= 	GATHER_EN;
--	probe8(0) <= 	alignfifo_aempty_s;
--	probe9(0) <= 	alignfifo_empty_s;
--
-- 
--    ila_filter : ila_1
--    port map
--    (
--    clk => MAIN_CLK,
--    probe0 => probe0,
--    probe1 => probe1,
--    probe2 => probe2,
--    probe3 => probe3,
--    probe4 => probe4,
--    probe5 => probe5,
--    probe6 => probe6, 
--    probe7 => probe7, 
--    probe8 => probe8,
--    probe9 => probe9 
--    );
	
	
	align_fifo_block : afifo_128x128
	port map
	(
		WR_CLK		=> MAIN_CLK,
		RD_CLK		=> ALIGN_FIFO_CLK,
		RST		=> RESET,
		WR_EN		=> alignfifo_we_s,
		RD_EN		=> ALIGN_FIFO_OE,
		DIN		=> alignfifo_data_s,
		
		DOUT		=> alignfifo_dout_s,
		ALMOST_FULL	=> alignfifo_afull_s,
		ALMOST_EMPTY	=> alignfifo_aempty_s,
		FULL		=> alignfifo_full_s,
		EMPTY		=> alignfifo_empty_s
	);

	ALIGN_FIFO_DATA		<= alignfifo_dout_s;
	ALIGN_FIFO_FULL		<= alignfifo_full_s;
	ALIGN_FIFO_AFULL	<= alignfifo_afull_s;
	ALIGN_FIFO_AEMPTY	<= alignfifo_aempty_s;
	ALIGN_FIFO_EMPTY	<= alignfifo_empty_s;


	process(RESET,flt_end_s,FLT_1ST_START)
	begin
		if (RESET = '1') or (flt_end_s = '1') then
			flt_start_s	<= '0';
		elsif FLT_1ST_START'event and FLT_1ST_START = '1' then
			flt_start_s	<= '1';
		end if;
	end process;
	
	process(RESET,MAIN_CLK)
	begin
		if (RESET = '1') then
			state_s			<= S0;
			flt_end_s		<= '0';
			alignfifo_we_s		<= '0';
			alignfifo_data_s	<= (others  => '0');
		elsif MAIN_CLK'event and MAIN_CLK = '1' then
			case state_s is
			when S0  =>
					if GATHER_EN = '1' then
						if flt_start_s = '1' then
							state_s	<= S1;
						else
							state_s	<= S0;
						end if;	
					else
						state_s	<= S0;
					end if;	
					flt_end_s		<= '0';
			when S1  =>
					alignfifo_we_s		<= '1';
					alignfifo_data_s	<= REAL_PDW_DATA;
					state_s	<= S2;
			when S2  =>
			       		state_s		<= S3;
					alignfifo_we_s	<= '0';
					flt_end_s	<= '1';
			when S3  =>
					state_s		<= S0;
					flt_end_s	<= '0';
			when others  => null;
			end case;
		end if;
	end process;
			
end filter_top;
