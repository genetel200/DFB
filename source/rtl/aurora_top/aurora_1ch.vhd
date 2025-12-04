--------------------------------------------------------------------------
-- File        : aurora_1ch.vhd                              
-- Discription : Aurora 1 Channel Interface Code
-- Version     : 2024/06/20 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2024.06.20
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

entity aurora_1ch is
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
end aurora_1ch;

architecture aurora_1ch of aurora_1ch is

	component frame_tx_proc
	port
	(
		RESET			: in	std_logic;	-- Reset Input
		MAIN_CLK		: in	std_logic;	-- GT User Clock Input

		FM_TXFIFO_CLK		: in	std_logic;
		FM_TXFIFO_WE		: in	std_logic;
		FM_TXFIFO_DATA		: in	std_logic_vector(127 downto 0);

		FM_TXFIFO_FULL		: out	std_logic;
		FM_TXFIFO_AFULL		: out	std_logic;
		FM_TXFIFO_EMPTY		: out	std_logic;
		FM_TXFIFO_AEMPTY	: out	std_logic;

		S_AXI_TX_TREADY		: in	std_logic;
		S_AXI_TX_TVALID		: out	std_logic;
		S_AXI_TX_TDATA		: out	std_logic_vector(31 downto 0)
	);
	end component;

	component frame_rx_proc
	port
	(
		RESET			: in	std_logic;				-- Reset Input
		MAIN_CLK		: in	std_logic;				-- GT User Clock Input
		PDW_TEST_EN		: in	std_logic;
		PDW_TEST_COUNT		: in	std_logic_vector(15 downto 0);
		PDW_TEST_PERIOD		: in	std_logic_vector(15 downto 0);
	
		FM_RXFIFO_CLK		: in	std_logic;
		FM_RXFIFO_OE		: in	std_logic;
		FM_RXFIFO_DATA		: out	std_logic_vector(127 downto 0);

		FM_RXFIFO_FULL		: out	std_logic;
		FM_RXFIFO_AFULL		: out	std_logic;
		FM_RXFIFO_EMPTY		: out	std_logic;
		FM_RXFIFO_AEMPTY	: out	std_logic;

		M_AXI_RX_TVALID		: in	std_logic;
		M_AXI_RX_TDATA		: in	std_logic_vector(31 downto 0);

		CRC_ERR_CNT		: out	std_logic_vector(7 downto 0)	-- CRC Error Count Value Output
	);
	end component;

	component test_pattern_gen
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
	end component;

	component gt_ctrl_proc
	port
	(
		PWR_RESET	: in	std_logic;			-- Reset Input
		INIT_CLK	: in	std_logic;			-- 40MHZ Clock input
		GATHER_EN	: in	std_logic;
		GT_SW_RESET	: in	std_logic;
		GT_SW_LOOPBACK	: in	std_logic_vector(2 downto 0);

		POWER_DOWN	: out	std_logic;
		RESET		: out	std_logic;
		GT_RESET	: out	std_logic;
		FM_RESET	: out	std_logic;
		LOOPBACK	: out	std_logic_vector(2 downto 0);	-- GT0 Loopback Control Output

		HARD_ERR	: in	std_logic;
		SOFT_ERR	: in	std_logic;
		LANE_UP		: in	std_logic;
		CHANNEL_UP	: in	std_logic;

		HARD_ERR_O	: out	std_logic;
		SOFT_ERR_O	: out	std_logic;
		LANE_UP_O	: out	std_logic;
		CHANNEL_UP_O	: out	std_logic
	);
	end component;

	component aurora_x4s
	port
	( 
		-- AXI TX Interface
		S_AXI_TX_TDATA		: in	std_logic_vector(0 to 31);
		S_AXI_TX_TVALID		: in	std_logic;
		S_AXI_TX_TREADY		: out	std_logic;

		-- AXI RX Interface
		M_AXI_RX_TDATA		: out	std_logic_vector(0 to 31);
		M_AXI_RX_TVALID		: out	std_logic;
	
		-- GT Serial I/O
		RXP			: in	std_logic;
		RXN			: in	std_logic;

		TXP			: out	std_logic;
		TXN			: out	std_logic;

		-- GT Reference Clock Interface
		GT_REFCLK1_P		: in	std_logic;
		GT_REFCLK1_N		: in	std_logic;

		GT_REFCLK1_OUT		: out	std_logic;
	
		-- Error Detection Interface
		HARD_ERR		: out	std_logic;
		SOFT_ERR		: out	std_logic;
		LANE_UP			: out	std_logic;
		CHANNEL_UP		: out	std_logic;
	
		-- System Interface
		USER_CLK_OUT		: out	std_logic;
		SYNC_CLK_OUT		: out	std_logic;
		GT_RESET		: in	std_logic;
		RESET			: in	std_logic;
		SYS_RESET_OUT		: out	std_logic;
		GT_RESET_OUT		: out	std_logic;
		POWER_DOWN		: in	std_logic;
		LOOPBACK		: in	std_logic_vector(2 downto 0);
		TX_LOCK			: out	std_logic;
		INIT_CLK_IN		: in	std_logic;
		TX_RESETDONE_OUT	: out	std_logic;
		RX_RESETDONE_OUT	: out	std_logic;
		LINK_RESET_OUT		: out	std_logic;
		
		--DRP Ports
		GT0_DRPADDR		: in	std_logic_vector(8 downto 0);
		GT0_DRPDI		: in	std_logic_vector(15 downto 0);
		GT0_DRPDO		: out	std_logic_vector(15 downto 0);
		GT0_DRPEN		: in	std_logic;
		GT0_DRPRDY		: out	std_logic;
		GT0_DRPWE		: in	std_logic;

		-- COMMON PORTS
		GT_POWERGOOD		: out	std_logic_vector(0 to 0);
		PLL_NOT_LOCKED_OUT	: out	std_logic
	);
	end component;

	constant low_c			: std_logic_vector(15 downto 0) := x"0000";

	signal s_axi_tx_tdata_s		: std_logic_vector(0 to 31);
	signal s_axi_tx_tvalid_s	: std_logic;
	signal s_axi_tx_tready_s	: std_logic;
	signal m_axi_rx_tdata_s		: std_logic_vector(0 to 31);
	signal m_axi_rx_tvalid_s	: std_logic;

	signal fm_reset_s		: std_logic;
	signal power_down_s		: std_logic;
	signal hard_err_s		: std_logic;
	signal soft_err_s		: std_logic;
	signal lane_up_s		: std_logic;
	signal channel_up_s		: std_logic;
	signal init_clk_s		: std_logic;
	signal reset_s			: std_logic;
	signal gt_reset_s		: std_logic;
	signal loopback_s		: std_logic_vector(2 downto 0);
	signal user_clk_s		: std_logic;
	signal pll_not_locked_out_s	: std_logic;

	signal gt_txfifo_afull_s	: std_logic;
	signal gt_txfifo_empty_s	: std_logic;
	signal fm_txfifo_we_s		: std_logic;
	signal fm_txfifo_data_s		: std_logic_vector(127 downto 0);

begin

---------------------------------------------------------
-- GT Control Interface
---------------------------------------------------------
	gt_ctrl_block : gt_ctrl_proc
	port map 
	(
		PWR_RESET	=> PWR_RESET,
		INIT_CLK	=> INIT_CLK,
		GATHER_EN	=> GATHER_EN,
		GT_SW_RESET	=> GT_SW_RESET,
		GT_SW_LOOPBACK	=> GT_SW_LOOPBACK,

		POWER_DOWN	=> power_down_s,
		RESET		=> reset_s,
		GT_RESET	=> gt_reset_s,
		FM_RESET	=> fm_reset_s,
		LOOPBACK	=> loopback_s,

		HARD_ERR	=> hard_err_s,
		SOFT_ERR	=> soft_err_s,
		LANE_UP		=> lane_up_s,
		CHANNEL_UP	=> channel_up_s,

		HARD_ERR_O	=> HARD_ERR,
		SOFT_ERR_O	=> SOFT_ERR,
		LANE_UP_O	=> LANE_UP,
		CHANNEL_UP_O	=> CHANNEL_UP
	);

---------------------------------------------------------
-- Test Pattern Generator
---------------------------------------------------------
	test_pattern_block : test_pattern_gen
	port map
	(
		RESET		=> fm_reset_s,
		MAIN_CLK	=> user_clk_s,
		GT_TX_START	=> GT_TX_START,
		FM_TXFIFO_AFULL	=> gt_txfifo_afull_s,
		FM_TXFIFO_EMPTY	=> gt_txfifo_empty_s,

		FM_TXFIFO_WE	=> fm_txfifo_we_s,
		FM_TXFIFO_DATA	=> fm_txfifo_data_s
	);

---------------------------------------------------------
-- Frame Controller
---------------------------------------------------------
	tx_proc_block : frame_tx_proc
	port map
	(
		RESET			=> fm_reset_s,
		MAIN_CLK		=> user_clk_s,

		FM_TXFIFO_CLK		=> user_clk_s,
		FM_TXFIFO_WE		=> fm_txfifo_we_s,
		FM_TXFIFO_DATA		=> fm_txfifo_data_s,

		FM_TXFIFO_FULL		=> GT_TXFIFO_FULL,
		FM_TXFIFO_AFULL		=> gt_txfifo_afull_s,
		FM_TXFIFO_AEMPTY	=> GT_TXFIFO_AEMPTY,
		FM_TXFIFO_EMPTY		=> gt_txfifo_empty_s,

		S_AXI_TX_TREADY		=> s_axi_tx_tready_s,
		S_AXI_TX_TVALID		=> s_axi_tx_tvalid_s,
		S_AXI_TX_TDATA		=> s_axi_tx_tdata_s(0 to 31)
	);

	GT_TXFIFO_AFULL	<= gt_txfifo_afull_s;
	GT_TXFIFO_EMPTY	<= gt_txfifo_empty_s;

	rx_proc_block : frame_rx_proc
	port map
	(
		RESET			=> fm_reset_s,
		MAIN_CLK		=> user_clk_s,
		PDW_TEST_EN		=> PDW_TEST_EN,
		PDW_TEST_COUNT		=> PDW_TEST_COUNT,
		PDW_TEST_PERIOD		=> PDW_TEST_PERIOD,
	
		FM_RXFIFO_CLK		=> GT_RXFIFO_CLK,
		FM_RXFIFO_OE		=> GT_RXFIFO_OE,
		FM_RXFIFO_DATA		=> GT_RXFIFO_DATA,

		FM_RXFIFO_FULL		=> GT_RXFIFO_FULL,
		FM_RXFIFO_AFULL		=> GT_RXFIFO_AFULL,
		FM_RXFIFO_EMPTY		=> GT_RXFIFO_EMPTY,
		FM_RXFIFO_AEMPTY	=> GT_RXFIFO_AEMPTY,

		M_AXI_RX_TVALID		=> m_axi_rx_tvalid_s,
		M_AXI_RX_TDATA		=> m_axi_rx_tdata_s(0 to 31),

		CRC_ERR_CNT		=> GT_CRCERR_CNT
	);

---------------------------------------------------------
-- Aurora Interface
---------------------------------------------------------
	aurora_block : aurora_x4s
	port map 
	( 
		-- AXI TX Interface
		S_AXI_TX_TDATA		=> s_axi_tx_tdata_s,
		S_AXI_TX_TVALID		=> s_axi_tx_tvalid_s,
		S_AXI_TX_TREADY		=> s_axi_tx_tready_s,

		-- AXI RX Interface
		M_AXI_RX_TDATA		=> m_axi_rx_tdata_s,
		M_AXI_RX_TVALID		=> m_axi_rx_tvalid_s,
	
		-- GT Serial I/O
		RXP			=> GT_RX_P,
		RXN			=> GT_RX_N,

		TXP			=> GT_TX_P,
		TXN			=> GT_TX_N,

		-- GT Reference Clock Interface
		GT_REFCLK1_P		=> GT_REFCLK_P,
		GT_REFCLK1_N		=> GT_REFCLK_N,

		GT_REFCLK1_OUT		=> open,
	
		-- Error Detection Interface
		HARD_ERR		=> hard_err_s,
		SOFT_ERR		=> soft_err_s,
		LANE_UP			=> lane_up_s,
		CHANNEL_UP		=> channel_up_s,
	
		-- System Interface
		INIT_CLK_IN		=> INIT_CLK,
		RESET			=> reset_s,
		GT_RESET		=> gt_reset_s,

		POWER_DOWN		=> power_down_s,
		LOOPBACK		=> loopback_s,

		USER_CLK_OUT		=> user_clk_s,
		SYNC_CLK_OUT		=> open,
		SYS_RESET_OUT		=> open,
		GT_RESET_OUT		=> open,

		TX_LOCK			=> open,
		TX_RESETDONE_OUT	=> open,
		RX_RESETDONE_OUT	=> open,
		LINK_RESET_OUT		=> open,
		
		--DRP Ports
		GT0_DRPADDR		=> low_c(8 downto 0),
		GT0_DRPDI		=> low_c(15 downto 0),
		GT0_DRPDO		=> open,
		GT0_DRPEN		=> low_c(0),
		GT0_DRPRDY		=> open,
		GT0_DRPWE		=> low_c(0),

		-- COMMON PORTS
		GT_POWERGOOD		=> open,
		PLL_NOT_LOCKED_OUT	=> pll_not_locked_out_s
	);

	GT_USER_CLK	<= user_clk_s;

end aurora_1ch;
