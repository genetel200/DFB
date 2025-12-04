--------------------------------------------------------------------------
-- File        : aurora_top.vhd                              
-- Discription : Aurora Top Code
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
use IEEE.numeric_std.all;
use IEEE.std_logic_unsigned.all;

entity aurora_top is
	port
	(
		PWR_RESET		: in	std_logic;
		APP_RESET		: in	std_logic;
		CLK_40M			: in	std_logic;
	
		GT_REFCLK_P		: in	std_logic;
		GT_REFCLK_N		: in	std_logic;

		GT_RX_P			: in	std_logic;
		GT_RX_N			: in	std_logic;

		GT_TX_P			: out	std_logic;
		GT_TX_N			: out	std_logic;

		GT_TX_START		: in	std_logic;
		GT_SW_RESET		: in	std_logic;
		GT_SW_LOOPBACK		: in	std_logic_vector(2 downto 0);

		GATHER_EN		: in	std_logic;
		PDW_TEST_EN		: in	std_logic;
		PDW_TEST_COUNT		: in	std_logic_vector(15 downto 0);
		PDW_TEST_PERIOD		: in	std_logic_vector(15 downto 0);

		ALIGN_FIFO_CLK		: in	std_logic;
		ALIGN_FIFO_OE		: in	std_logic;
		ALIGN_FIFO_FULL		: out	std_logic;
		ALIGN_FIFO_AFULL	: out	std_logic;
		ALIGN_FIFO_AEMPTY	: out	std_logic;
		ALIGN_FIFO_EMPTY	: out	std_logic;
		ALIGN_FIFO_DATA		: out	std_logic_vector(127 downto 0);

		GT_RXFIFO_FULL		: out	std_logic;
		GT_RXFIFO_AFULL		: out	std_logic;
		GT_RXFIFO_AEMPTY	: out	std_logic;
		GT_RXFIFO_EMPTY		: out	std_logic;
		GT_TXFIFO_FULL		: out	std_logic;
		GT_TXFIFO_AFULL		: out	std_logic;
		GT_TXFIFO_AEMPTY	: out	std_logic;
		GT_TXFIFO_EMPTY		: out	std_logic;
		GT_CRCERR_CNT		: out	std_logic_vector(7 downto 0);

		GT_USER_CLK		: out	std_logic;
		GT_RX_DATA		: out	std_logic_vector(127 downto 0);

		GT_HARD_ERR		: out	std_logic;
		GT_SOFT_ERR		: out	std_logic;
		GT_LANE_UP		: out	std_logic;
		GT_CHANNEL_UP		: out	std_logic
	);
end aurora_top;
	
architecture aurora_top of aurora_top is
	
	component aurora_1ch 
	port
	(
		PWR_RESET		: in	std_logic;
		INIT_CLK		: in	std_logic;
		GATHER_EN		: in	std_logic;
		PDW_TEST_EN		: in	std_logic;
		PDW_TEST_COUNT		: in	std_logic_vector(15 downto 0);
		PDW_TEST_PERIOD		: in	std_logic_vector(15 downto 0);
		GT_SW_RESET		: in	std_logic;
		GT_SW_LOOPBACK		: in	std_logic_vector(2 downto 0);
		GT_TX_START		: in	std_logic;

		GT_REFCLK_P		: in	std_logic;
		GT_REFCLK_N		: in	std_logic;

		GT_RX_P			: in	std_logic;
		GT_RX_N			: in	std_logic;

		GT_TX_P			: out	std_logic;
		GT_TX_N			: out	std_logic;

		GT_USER_CLK		: out	std_logic;
		GT_TXFIFO_FULL		: out	std_logic;
		GT_TXFIFO_AFULL		: out	std_logic;
		GT_TXFIFO_EMPTY		: out	std_logic;
		GT_TXFIFO_AEMPTY	: out	std_logic;

		GT_RXFIFO_CLK		: in	std_logic;
		GT_RXFIFO_OE		: in	std_logic;
		GT_RXFIFO_DATA		: out	std_logic_vector(127 downto 0);
		GT_RXFIFO_FULL		: out	std_logic;
		GT_RXFIFO_AFULL		: out	std_logic;
		GT_RXFIFO_AEMPTY	: out	std_logic;
		GT_RXFIFO_EMPTY		: out	std_logic;
		GT_CRCERR_CNT		: out	std_logic_vector(7 downto 0);

		HARD_ERR		: out	std_logic;
		SOFT_ERR		: out	std_logic;
		LANE_UP			: out	std_logic;
		CHANNEL_UP		: out	std_logic
	);
	end component;
	
	component gt_data_loader
	port
	(
		RESET			: in	std_logic;
		MAIN_CLK		: in	std_logic;
		PDW_TEST_EN		: in	std_logic;
		GT_RXFIFO_EMPTY		: in	std_logic;
		GT_RXFIFO_AEMPTY	: in	std_logic;
		GT_RXFIFO_FULL		: in	std_logic;
		GT_RXFIFO_AFULL		: in	std_logic;
		GT_RXFIFO_DATA		: in	std_logic_vector(127 downto 0);
		
		GT_RXFIFO_CLK		: out	std_logic;
		GT_RXFIFO_OE		: out	std_logic;
		FLT_1ST_START		: out	std_logic;
		REAL_BAND_DATA		: out	std_logic_vector(1 downto 0);
		REAL_STAT_DATA		: out	std_logic_vector(3 downto 0);
		REAL_DIR_DATA		: out	std_logic_vector(15 downto 0);
		REAL_FREQ_DATA		: out	std_logic_vector(15 downto 0);
		REAL_PW_DATA		: out	std_logic_vector(15 downto 0);
		REAL_TOA_DATA		: out	std_logic_vector(31 downto 0);
		GT_RX_DATA		: out	std_logic_vector(127 downto 0);
		REAL_PDW_DATA		: out	std_logic_vector(127 downto 0)
	);
	end component;
	
	component filter_top
	port (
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
	end component;
	
	signal gt_user_clk_s		: std_logic;
	signal gt_txfifo_empty_s	: std_logic;
	signal gt_txfifo_aempty_s	: std_logic;
	signal gt_txfifo_full_s		: std_logic;
	signal gt_txfifo_afull_s	: std_logic;
	signal gt_rxfifo_oe_s		: std_logic;
	signal gt_rxfifo_clk_s		: std_logic;
	signal gt_rxfifo_data_s		: std_logic_vector(127 downto 0);
	signal gt_rxfifo_empty_s	: std_logic;
	signal gt_rxfifo_aempty_s	: std_logic;
	signal gt_rxfifo_full_s		: std_logic;
	signal gt_rxfifo_afull_s	: std_logic;
	
	signal flt_1st_start_s		: std_logic;
	signal real_band_data_s		: std_logic_vector(1 downto 0);
	signal real_stat_data_s		: std_logic_vector(3 downto 0);
	signal real_dir_data_s		: std_logic_vector(15 downto 0);
	signal real_freq_data_s		: std_logic_vector(15 downto 0);
	signal real_pw_data_s		: std_logic_vector(15 downto 0);
	signal real_toa_data_s		: std_logic_vector(31 downto 0);
	signal real_pdw_data_s		: std_logic_vector(127 downto 0);

begin
--------------------------------------------------------------------------
-- Aurora Interface
--------------------------------------------------------------------------
	aurora_if_block : aurora_1ch 
	port map
	(
		PWR_RESET		=> PWR_RESET,
		INIT_CLK		=> CLK_40M,
		GATHER_EN		=> GATHER_EN,
		PDW_TEST_EN		=> PDW_TEST_EN,
		PDW_TEST_COUNT		=> PDW_TEST_COUNT,
		PDW_TEST_PERIOD		=> PDW_TEST_PERIOD,
		GT_SW_RESET		=> GT_SW_RESET,
		GT_SW_LOOPBACK		=> GT_SW_LOOPBACK,
		GT_TX_START		=> GT_TX_START,

		GT_REFCLK_P		=> GT_REFCLK_P,
		GT_REFCLK_N		=> GT_REFCLK_N,

		GT_RX_P			=> GT_RX_P,
		GT_RX_N			=> GT_RX_N,

		GT_TX_P			=> GT_TX_P,
		GT_TX_N			=> GT_TX_N,
		
		GT_USER_CLK		=> gt_user_clk_s,
		GT_TXFIFO_FULL		=> gt_txfifo_full_s,
		GT_TXFIFO_AFULL		=> gt_txfifo_afull_s,
		GT_TXFIFO_AEMPTY	=> gt_txfifo_aempty_s,
		GT_TXFIFO_EMPTY		=> gt_txfifo_empty_s,

		GT_RXFIFO_CLK		=> gt_rxfifo_clk_s,
		GT_RXFIFO_OE		=> gt_rxfifo_oe_s,
		GT_RXFIFO_DATA		=> gt_rxfifo_data_s,
		GT_RXFIFO_FULL		=> gt_rxfifo_full_s,
		GT_RXFIFO_AFULL		=> gt_rxfifo_afull_s,
		GT_RXFIFO_AEMPTY	=> gt_rxfifo_aempty_s,
		GT_RXFIFO_EMPTY		=> gt_rxfifo_empty_s,
		GT_CRCERR_CNT		=> GT_CRCERR_CNT,

		HARD_ERR		=> GT_HARD_ERR,
		SOFT_ERR		=> GT_SOFT_ERR,
		LANE_UP			=> GT_LANE_UP,
		CHANNEL_UP		=> GT_CHANNEL_UP
	);
	
	GT_RXFIFO_EMPTY		<= gt_rxfifo_empty_s;
	GT_RXFIFO_AEMPTY	<= gt_rxfifo_aempty_s;
	GT_RXFIFO_FULL		<= gt_rxfifo_full_s;
	GT_RXFIFO_AFULL		<= gt_rxfifo_afull_s;
	GT_TXFIFO_EMPTY		<= gt_txfifo_empty_s;
	GT_TXFIFO_AEMPTY	<= gt_txfifo_aempty_s;
	GT_TXFIFO_FULL		<= gt_txfifo_full_s;
	GT_TXFIFO_AFULL		<= gt_txfifo_afull_s;
	
--------------------------------------------------------------------------
-- GT Data Selecter
--------------------------------------------------------------------------
	data_loader_block : gt_data_loader
	port map
	(
		RESET			=> APP_RESET,
		MAIN_CLK		=> gt_user_clk_s,
		PDW_TEST_EN		=> PDW_TEST_EN,
		GT_RXFIFO_FULL		=> gt_rxfifo_full_s,
		GT_RXFIFO_AFULL		=> gt_rxfifo_afull_s,
		GT_RXFIFO_AEMPTY	=> gt_rxfifo_aempty_s,
		GT_RXFIFO_EMPTY		=> gt_rxfifo_empty_s,
		GT_RXFIFO_DATA		=> gt_rxfifo_data_s,
		
		GT_RXFIFO_CLK		=> gt_rxfifo_clk_s,
		GT_RXFIFO_OE		=> gt_rxfifo_oe_s,
		FLT_1ST_START		=> flt_1st_start_s,
		REAL_BAND_DATA		=> real_band_data_s,
		REAL_STAT_DATA		=> real_stat_data_s,
		REAL_DIR_DATA		=> real_dir_data_s,
		REAL_FREQ_DATA		=> real_freq_data_s,
		REAL_PW_DATA		=> real_pw_data_s,
		REAL_TOA_DATA		=> real_toa_data_s,
		GT_RX_DATA		=> GT_RX_DATA,
		REAL_PDW_DATA		=> real_pdw_data_s
	);
	
--------------------------------------------------------------------------
-- Front/1st Filter
--------------------------------------------------------------------------
	filter_block : filter_top
	port map
	(
		RESET			=> APP_RESET,
		MAIN_CLK		=> gt_user_clk_s,
		ALIGN_FIFO_CLK		=> ALIGN_FIFO_CLK,
		ALIGN_FIFO_OE		=> ALIGN_FIFO_OE,
		GATHER_EN		=> GATHER_EN,
		FLT_1ST_START		=> flt_1st_start_s,
		REAL_BAND_DATA		=> real_band_data_s,
		REAL_STAT_DATA		=> real_stat_data_s,
		REAL_DIR_DATA		=> real_dir_data_s,
		REAL_FREQ_DATA		=> real_freq_data_s,
		REAL_PW_DATA		=> real_pw_data_s,
		REAL_PDW_DATA		=> real_pdw_data_s,
		
		ALIGN_FIFO_FULL		=> ALIGN_FIFO_FULL,
		ALIGN_FIFO_AFULL	=> ALIGN_FIFO_AFULL,
		ALIGN_FIFO_AEMPTY	=> ALIGN_FIFO_AEMPTY,
		ALIGN_FIFO_EMPTY	=> ALIGN_FIFO_EMPTY,
		ALIGN_FIFO_DATA		=> ALIGN_FIFO_DATA
	);
	
	GT_USER_CLK	<= gt_user_clk_s;
	
end aurora_top;
