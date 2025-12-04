--------------------------------------------------------------------------
-- Project     : 전자전체계용 탐지필터판
-- File        : dfb_top.vhd                              
-- Discription : DFB FPGA Top Code
-- Version     : 2025/06/20 - Rev. 1.0
--
-- Revised     : 
--
--	1. V1.0	- 2025.06.20
--	   - VT-TFB Foundation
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

library UNISIM;
use UNISIM.VCOMPONENTS.all;

entity dfb_top is
	generic
	(
		MAJ_VER 	: std_logic_vector(7 downto 0)	:= x"01";
		MIN_VER 	: std_logic_vector(7 downto 0)	:= x"03";
		BD_ID		: std_logic_vector(3 downto 0)	:= x"3";	-- x"9" = 추적스캔판, x"3" = 탐지필터판
		DEVICE_ID 	: std_logic_vector(31 downto 0) := x"D3643EE0"; -- 하위(7:0)->I2C ADDR : x"B0" = 추적스캔판, x"E0" = 탐지필터판
		RESET_DELAY	: std_logic_vector(19 downto 0) := x"30D40"	-- 5mS
	);
	port
	(
-- Board Control Interface
		SYS_RESETB		: in	std_logic; 
		GA			: in	std_logic_vector(5 downto 0);

		GTH_DIFF_CLK_P		: in	std_logic; 
		GTH_DIFF_CLK_N		: in	std_logic; 

-- I2C Interface
		I2C_SCL			: in	std_logic;
		I2C_SDA			: inout	std_logic;

-- GT Interface
		F224_MGT0CLK_P		: in	std_logic; 
		F224_MGT0CLK_N		: in	std_logic; 
		F224_GTH0_RX_P		: in	std_logic; 
		F224_GTH0_RX_N		: in	std_logic; 
		F224_GTH0_TX_P		: out	std_logic; 
		F224_GTH0_TX_N		: out	std_logic; 

-- DDR Interface
		C0_SYS_CLK_P		: in	std_logic;
		C0_SYS_CLK_N		: in	std_logic;
		C0_DDR_RESET_N		: out	std_logic;
		C0_DDR_ACT_N		: out	std_logic;
		C0_DDR_DQ		: inout	std_logic_vector(31 downto 0);
		C0_DDR_DM_N		: inout	std_logic_vector(3 downto 0);
		C0_DDR_ADR		: out	std_logic_vector(16 downto 0);
		C0_DDR_BA		: out	std_logic_vector(1 downto 0);
		C0_DDR_BG		: out	std_logic_vector(0 to 0);
		C0_DDR_CS_N		: out	std_logic_vector(0 to 0);
		C0_DDR_ODT		: out	std_logic_vector(0 to 0);
		C0_DDR_CKE		: out	std_logic_vector(0 to 0);
		C0_DDR_DQS_T		: inout	std_logic_vector(3 downto 0);
		C0_DDR_DQS_C		: inout	std_logic_vector(3 downto 0);
		C0_DDR_CK_T		: out	std_logic_vector(0 to 0);
		C0_DDR_CK_C		: out	std_logic_vector(0 to 0);

		C1_SYS_CLK_P		: in	std_logic;
		C1_SYS_CLK_N		: in	std_logic;
		C1_DDR_RESET_N		: out	std_logic;
		C1_DDR_ACT_N		: out	std_logic;
		C1_DDR_DQ		: inout	std_logic_vector(31 downto 0);
		C1_DDR_DM_N		: inout	std_logic_vector(3 downto 0);
		C1_DDR_ADR		: out	std_logic_vector(16 downto 0);
		C1_DDR_BA		: out	std_logic_vector(1 downto 0);
		C1_DDR_BG		: out	std_logic_vector(0 to 0);
		C1_DDR_CS_N		: out	std_logic_vector(0 to 0);
		C1_DDR_ODT		: out	std_logic_vector(0 to 0);
		C1_DDR_CKE		: out	std_logic_vector(0 to 0);
		C1_DDR_DQS_T		: inout	std_logic_vector(3 downto 0);
		C1_DDR_DQS_C		: inout	std_logic_vector(3 downto 0);
		C1_DDR_CK_T		: out	std_logic_vector(0 to 0);
		C1_DDR_CK_C		: out	std_logic_vector(0 to 0);
		
-- PCIE(Internal) Interface
		F225_MGT0CLK_P		: in	std_logic_vector(0 to 0); 
		F225_MGT0CLK_N		: in	std_logic_vector(0 to 0); 
		PCIE_RX_P		: in	std_logic_vector(0 to 0); 
		PCIE_RX_N		: in	std_logic_vector(0 to 0); 
		PCIE_TX_P		: out	std_logic_vector(0 to 0); 
		PCIE_TX_N		: out	std_logic_vector(0 to 0)
	);
end dfb_top;

architecture dfb_top of dfb_top is

	component clock_top
	port
	(
		SYS_CLK_P	: in	std_logic;
		SYS_CLK_N	: in	std_logic;

		CLK_100M	: out	std_logic;
		CLK_40M		: out	std_logic;
		CLK_1MS		: out	std_logic;
		PLL_LOCKED	: out	std_logic
	);
	end component;

	component reset_top
	port
	(
		MAIN_CLK	: in	std_logic;	-- 40MHz
		SYS_RESETB	: in	std_logic;
		SW_RESET	: in	std_logic;
		PLL_LOCKED	: in	std_logic;
		PCIE_LOCAL_RST	: in	std_logic;
	
		PCIE_PRSTB	: out	std_logic;
		DDR_RESET	: out	std_logic;
		APP_RESET	: out	std_logic
	);
	end component;

	component i2c_top
	generic
	(
		DEVICE_ID	: std_logic_vector(31 downto 0) := x"D3643EB0";
		BD_ID		: std_logic_vector(3 downto 0)	:= x"9"
	);
	port
	(
		RESET		: in	std_logic;
		MAIN_CLK	: in	std_logic;
		GA		: in	std_logic_vector(5 downto 0);
		BIT_REG_DATA	: in	std_logic_vector(31 downto 0);
		BIT_DDR_DATA	: in	std_logic_vector(31 downto 0);

		I2C_SCL		: in	std_logic;
		I2C_SDA		: inout	std_logic
	);
	end component;

	component pcie_dma
	port 
	(
		PCIE_PRSTB 		: in	std_logic;
		PCIE_REFCLK_CLK_P 	: in	std_logic_vector(0 to 0);
		PCIE_REFCLK_CLK_N 	: in	std_logic_vector(0 to 0);
		PCIE_IRQ 		: in	std_logic_vector(0 to 0);
		PCIE_RXN 		: in	std_logic_vector(0 to 0);
		PCIE_RXP 		: in	std_logic_vector(0 to 0);
		PCIE_TXN 		: out	std_logic_vector(0 to 0);
		PCIE_TXP 		: out	std_logic_vector(0 to 0);
		PCIE_LINK_UP 		: out	std_logic;

		PCIE_LOCAL_DOUT	 	: in	std_logic_vector(31 downto 0);
		PCIE_LOCAL_CLK 		: out	std_logic;
		PCIE_LOCAL_EN		: out	std_logic;
		PCIE_LOCAL_RST 		: out	std_logic;
		PCIE_LOCAL_WE 		: out	std_logic_vector(3 downto 0);
		PCIE_LOCAL_ADDR 	: out	std_logic_vector(15 downto 0);
		PCIE_LOCAL_DIN		: out	std_logic_vector(31 downto 0);

-- DDR Interface
		C0_SYS_CLK_P		: in	std_logic;
		C0_SYS_CLK_N		: in	std_logic;
		C0_DDR_RESET_N		: out	std_logic;
		C0_DDR_ACT_N		: out	std_logic;
		C0_DDR_DQ		: inout	std_logic_vector(31 downto 0);
		C0_DDR_DM_N		: inout	std_logic_vector(3 downto 0);
		C0_DDR_ADR		: out	std_logic_vector(16 downto 0);
		C0_DDR_BA		: out	std_logic_vector(1 downto 0);
		C0_DDR_BG		: out	std_logic_vector(0 to 0);
		C0_DDR_CS_N		: out	std_logic_vector(0 to 0);
		C0_DDR_ODT		: out	std_logic_vector(0 to 0);
		C0_DDR_CKE		: out	std_logic_vector(0 to 0);
		C0_DDR_DQS_T		: inout	std_logic_vector(3 downto 0);
		C0_DDR_DQS_C		: inout	std_logic_vector(3 downto 0);
		C0_DDR_CK_T		: out	std_logic_vector(0 to 0);
		C0_DDR_CK_C		: out	std_logic_vector(0 to 0);
		C0_UI_CLK		: out	std_logic;

		C1_SYS_CLK_P		: in	std_logic;
		C1_SYS_CLK_N		: in	std_logic;
		C1_DDR_RESET_N		: out	std_logic;
		C1_DDR_ACT_N		: out	std_logic;
		C1_DDR_DQ		: inout	std_logic_vector(31 downto 0);
		C1_DDR_DM_N		: inout	std_logic_vector(3 downto 0);
		C1_DDR_ADR		: out	std_logic_vector(16 downto 0);
		C1_DDR_BA		: out	std_logic_vector(1 downto 0);
		C1_DDR_BG		: out	std_logic_vector(0 to 0);
		C1_DDR_CS_N		: out	std_logic_vector(0 to 0);
		C1_DDR_ODT		: out	std_logic_vector(0 to 0);
		C1_DDR_CKE		: out	std_logic_vector(0 to 0);
		C1_DDR_DQS_T		: inout	std_logic_vector(3 downto 0);
		C1_DDR_DQS_C		: inout	std_logic_vector(3 downto 0);
		C1_DDR_CK_T		: out	std_logic_vector(0 to 0);
		C1_DDR_CK_C		: out	std_logic_vector(0 to 0);
		C1_UI_CLK		: out	std_logic;
		DDR_INIT_DONE		: out	std_logic_vector(1 downto 0);
-- DDR Arbiter
		DDR_RESET		: in	std_logic;
		APP_RESET		: in	std_logic;
		CLK_1MS			: in	std_logic;
		GT_USER_CLK		: in	std_logic;
		TIMER_VALUE		: in	std_logic_vector(31 downto 0);
		PDW_NO_VALUE		: in	std_logic_vector(9 downto 0);
		ALIGN_FIFO_FULL		: in	std_logic;
		ALIGN_FIFO_AFULL	: in	std_logic;
		ALIGN_FIFO_AEMPTY	: in	std_logic;
		ALIGN_FIFO_EMPTY	: in	std_logic;
		ALIGN_FIFO_DATA		: in	std_logic_vector(127 downto 0);
---
		DDR_TEST_EN		: in	std_logic;
		DDR_RD_START		: in	std_logic;
----
		BIT_REG_DATA		: in	std_logic_vector(31 downto 0);
		BIT_DDR_DATA		: out	std_logic_vector(31 downto 0);
		INTR_STATUS		: out	std_logic_vector(3 downto 0);
		INTR_CH_NO		: out	std_logic_vector(8 downto 0);
		INTR_BUF_NO		: out	std_logic_vector(8 downto 0);
		INTR_PDW_CNT		: out	std_logic_vector(9 downto 0);
		AXI_ERROR		: out	std_logic;

		ALIGN_FIFO_CLK		: out	std_logic;
		ALIGN_FIFO_OE		: out	std_logic;
		INTR_FIFO_FULL		: out	std_logic;
		INTR_FIFO_AFULL		: out	std_logic;
		INTR_FIFO_AEMPTY	: out	std_logic;
		INTR_FIFO_EMPTY		: out	std_logic
	);
	end component;
	
	component dfb_register
	generic
	(
		MAJ_VER 	: std_logic_vector(7 downto 0)	:= x"01";
		MIN_VER 	: std_logic_vector(7 downto 0)	:= x"03";
		BD_ID		: std_logic_vector(3 downto 0)	:= x"9";	-- x"9" = 추적스캔판, x"3" = 탐지필터판
		DEVICE_ID 	: std_logic_vector(31 downto 0) := x"D3643E72"  -- 하위(7:0)->I2C ADDR : x"72" = 추적스캔판, x"E2" = 탐지필터판
	);
	port
	(
		PCIE_PRSTB		: in	std_logic;
		RESET			: in	std_logic;
		MAIN_CLK		: in	std_logic;

-- PCIE Interface
		LOCAL_CLK		: in	std_logic;
		LOCAL_EN		: in	std_logic;
		LOCAL_WE		: in	std_logic_vector(3 downto 0);
		LOCAL_ADDR		: in	std_logic_vector(15 downto 0);
		LOCAL_DIN		: in	std_logic_vector(31 downto 0);
		LOCAL_DOUT		: out	std_logic_vector(31 downto 0);
		PCIE_IRQ		: out	std_logic;

		GA			: in	std_logic_vector(5 downto 0);

-- PCIE Local Fifo Interface
		INTR_FIFO_FULL		: in	std_logic;
		INTR_FIFO_AFULL		: in	std_logic;
		INTR_FIFO_AEMPTY	: in	std_logic;
		INTR_FIFO_EMPTY		: in	std_logic;
--
		DDR_INIT_DONE		: in	std_logic_vector(1 downto 0);
		AXI_ERROR		: in	std_logic;

		DDR_TEST_EN		: out	std_logic;
		GATHER_EN		: out	std_logic;
		PDW_TEST_EN		: out	std_logic;
		PDW_TEST_COUNT		: out	std_logic_vector(15 downto 0);
		PDW_TEST_PERIOD		: out	std_logic_vector(15 downto 0);
		DDR_RD_START		: out 	std_logic; 
--
		SW_RESET		: out	std_logic;
		BIT_DDR_DATA		: in	std_logic_vector(31 downto 0);
		BIT_REG_DATA		: out	std_logic_vector(31 downto 0);

		INTR_STATUS		: in	std_logic_vector(3 downto 0);
		INTR_CH_NO		: in	std_logic_vector(8 downto 0);
		INTR_BUF_NO		: in	std_logic_vector(8 downto 0);
		INTR_PDW_CNT		: in	std_logic_vector(9 downto 0);
		TIMER_VALUE		: out	std_logic_vector(31 downto 0);
		PDW_NO_VALUE		: out	std_logic_vector(15 downto 0);

		ALIGN_FIFO_FULL		: in	std_logic;
		ALIGN_FIFO_AFULL	: in	std_logic;
		ALIGN_FIFO_AEMPTY	: in	std_logic;
		ALIGN_FIFO_EMPTY	: in	std_logic;

-- Aurora Interface
		GT_TX_START		: out	std_logic;
		GT_SW_RESET		: out	std_logic;
		GT_SW_LOOPBACK		: out	std_logic_vector(2 downto 0);
		GT_CRCERR_CNT		: in	std_logic_vector(7 downto 0);
		GT_HARD_ERR		: in	std_logic;
		GT_SOFT_ERR		: in	std_logic;
		GT_LANE_UP		: in	std_logic;
		GT_CHANNEL_UP		: in	std_logic;
		GT_TXFIFO_FULL		: in	std_logic;
		GT_TXFIFO_AFULL		: in	std_logic;
		GT_TXFIFO_AEMPTY	: in	std_logic;
		GT_TXFIFO_EMPTY		: in	std_logic;
		GT_RXFIFO_FULL		: in	std_logic;
		GT_RXFIFO_AFULL		: in	std_logic;
		GT_RXFIFO_AEMPTY	: in	std_logic;
		GT_RXFIFO_EMPTY		: in	std_logic;
		GT_RX_DATA		: in	std_logic_vector(127 downto 0)
	);
	end component;

	component aurora_top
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
		PDW_TEST_COUNT		: out	std_logic_vector(15 downto 0);
		PDW_TEST_PERIOD		: out	std_logic_vector(15 downto 0);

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
	end component;

	constant low_c 			: std_logic_vector(31 downto 0) := (others => '0');
	signal clk_1ms_s		: std_logic;
	signal clk_40m_s		: std_logic;
	signal clk_100m_s		: std_logic;

	signal fpga_rstb_s		: std_logic;
	signal sys_rstb_s		: std_logic;
	signal pwr_rstb_s		: std_logic;

	signal pcie_prstb_s		: std_logic;
	signal pwr_reset_s		: std_logic;
	signal ddr_reset_s		: std_logic;
	signal app_reset_s		: std_logic;
	signal sw_reset_s		: std_logic;

	signal pll_locked_s		: std_logic;

	signal pcie_local_dout_s 	: std_logic_vector(31 downto 0);
	signal pcie_local_clk_s 	: std_logic;
	signal pcie_local_en_s 		: std_logic;
	signal pcie_local_rst_s 	: std_logic;
	signal pcie_local_we_s 		: std_logic_vector(3 downto 0);
	signal pcie_local_addr_s 	: std_logic_vector(15 downto 0);
	signal pcie_local_din_s 	: std_logic_vector(31 downto 0);
	signal pcie_linkup_s 		: std_logic;

	signal pcie_irq_s 		: std_logic_vector(0 to 0);
	signal pcie_irq_ack_s 		: std_logic_vector(0 to 0);

	signal gt_tx_start_s		: std_logic;
	signal gt_sw_reset_s		: std_logic;
	signal gt_sw_loopback_s		: std_logic_vector(2 downto 0);
	signal gt_rx_data_s		: std_logic_vector(127 downto 0);
	signal gt_txfifo_full_s		: std_logic;
	signal gt_txfifo_afull_s	: std_logic;
	signal gt_txfifo_empty_s	: std_logic;
	signal gt_txfifo_aempty_s	: std_logic;

	signal gt_rxfifo_full_s		: std_logic;
	signal gt_rxfifo_afull_s	: std_logic;
	signal gt_rxfifo_empty_s	: std_logic;
	signal gt_rxfifo_aempty_s	: std_logic;
	signal gt_crcerr_cnt_s		: std_logic_vector(7 downto 0);
	signal gt_hard_err_s		: std_logic;
	signal gt_soft_err_s		: std_logic;
	signal gt_lane_up_s		: std_logic;
	signal gt_channel_up_s		: std_logic;
	signal gt_user_clk_s		: std_logic;

	signal ddr_test_en_s		: std_logic;
	signal gather_en_s		: std_logic;
	signal pdw_test_en_s		: std_logic;
	signal pdw_test_count_s		: std_logic_vector(15 downto 0);
	signal pdw_test_period_s	: std_logic_vector(15 downto 0);
	signal ddr_rd_start_s		: std_logic;

	------
	signal intr_status_s		: std_logic_vector(3 downto 0);
	signal intr_ch_no_s 		: std_logic_vector(8 downto 0);
	signal intr_buf_no_s		: std_logic_vector(8 downto 0);
	signal intr_pdw_cnt_s 		: std_logic_vector(9 downto 0);
	signal gtx_rxbuf_reset_s	: std_logic_vector(127 downto 0);

	signal alignfifo_clk_s 		: std_logic;
	signal alignfifo_oe_s		: std_logic;
	signal alignfifo_full_s		: std_logic;
	signal alignfifo_afull_s	: std_logic;
	signal alignfifo_aempty_s	: std_logic;
	signal alignfifo_empty_s	: std_logic;
	signal alignfifo_data_s		: std_logic_vector(127 downto 0);
	
	signal timer_value_s		: std_logic_vector(31 downto 0);
	signal pdw_no_value_s 		: std_logic_vector(15 downto 0);
	
	signal ddr_init_done_s 		: std_logic_vector(1 downto 0);
	signal bit_ddr_data_s		: std_logic_vector(31 downto 0);
	signal bit_reg_data_s		: std_logic_vector(31 downto 0);
	
	signal intrfifo_full_s 		: std_logic;
	signal intrfifo_afull_s		: std_logic;
	signal intrfifo_aempty_s 	: std_logic;
	signal intrfifo_empty_s		: std_logic;
	
	signal ga_s		 	: std_logic_vector(5 downto 0);

	signal axi_error_s 		: std_logic;
	signal c0_ui_clk_s 		: std_logic;
	signal c1_ui_clk_s 		: std_logic;

	signal ddr_test_d0_s		: std_logic;
	signal ddr_test_d1_s		: std_logic;
	signal ddr_app_reset_s		: std_logic;

begin

	ga_s	<= GA;

---------------------------------------------------------
-- System Clock 
---------------------------------------------------------
	clock_block : clock_top
	port map
	(
		SYS_CLK_P	=> GTH_DIFF_CLK_P,
		SYS_CLK_N	=> GTH_DIFF_CLK_N,

		CLK_100M	=> clk_100m_s,
		CLK_40M		=> clk_40m_s,
		CLK_1MS		=> clk_1ms_s,
		PLL_LOCKED	=> pll_locked_s
	);

---------------------------------------------------------
-- Board System Reset
---------------------------------------------------------
	reset_block : reset_top
	port map
	(
		MAIN_CLK	=> clk_40m_s,
		SYS_RESETB	=> SYS_RESETB,
		SW_RESET	=> sw_reset_s,
		PLL_LOCKED	=> pll_locked_s,
		PCIE_LOCAL_RST	=> pcie_local_rst_s,
	
		PCIE_PRSTB	=> pcie_prstb_s,
		DDR_RESET	=> ddr_reset_s,
		APP_RESET	=> app_reset_s
	);

---------------------------------------------------------
-- DDR TEST Mode 변경시 Reset
---------------------------------------------------------
	process(app_reset_s,pcie_local_clk_s)
	begin
		if (app_reset_s = '1') then
			ddr_test_d0_s	<= '0';
			ddr_test_d1_s	<= '0';
		elsif pcie_local_clk_s'event and pcie_local_clk_s = '1' then
			ddr_test_d0_s	<= ddr_test_en_s;
			ddr_test_d1_s	<= ddr_test_d0_s;
		end if;
	end process;

	ddr_app_reset_s	<= ddr_reset_s or app_reset_s or
		           (not ddr_init_done_s(0)) or (not ddr_init_done_s(1)) or 
			   (ddr_test_en_s and not ddr_test_d1_s) or
			   (not ddr_test_en_s and ddr_test_d1_s);

---------------------------------------------------------
-- I2C Device 
---------------------------------------------------------
	i2c_block : i2c_top
	generic map
	(
		DEVICE_ID	=> DEVICE_ID,
		BD_ID		=> BD_ID
	)
	port map
	(
		RESET		=> app_reset_s,
		MAIN_CLK	=> clk_40m_s,
		GA		=> ga_s,
		BIT_REG_DATA	=> bit_reg_data_s,
		BIT_DDR_DATA	=> bit_ddr_data_s,

		I2C_SCL		=> I2C_SCL,
		I2C_SDA		=> I2C_SDA
	);

---------------------------------------------------------
-- PCIe Block
---------------------------------------------------------
	pcie_block : pcie_dma
	port map
	(
		PCIE_PRSTB 		=> pcie_prstb_s,
		PCIE_REFCLK_CLK_P 	=> F225_MGT0CLK_P,
		PCIE_REFCLK_CLK_N 	=> F225_MGT0CLK_N,
		PCIE_IRQ 		=> pcie_irq_s,
		PCIE_RXN 		=> PCIE_RX_N,
		PCIE_RXP 		=> PCIE_RX_P,
		PCIE_TXN 		=> PCIE_TX_N,
		PCIE_TXP 		=> PCIE_TX_P,
		PCIE_LINK_UP 		=> pcie_linkup_s,

		PCIE_LOCAL_DOUT	 	=> pcie_local_dout_s,
		PCIE_LOCAL_CLK 		=> pcie_local_clk_s,
		PCIE_LOCAL_EN		=> pcie_local_en_s,
		PCIE_LOCAL_RST 		=> pcie_local_rst_s,
		PCIE_LOCAL_WE 		=> pcie_local_we_s,
		PCIE_LOCAL_ADDR 	=> pcie_local_addr_s,
		PCIE_LOCAL_DIN		=> pcie_local_din_s,

-- DDR Interface
		C0_SYS_CLK_P		=> C0_SYS_CLK_P,
		C0_SYS_CLK_N		=> C0_SYS_CLK_N,
		C0_DDR_RESET_N		=> C0_DDR_RESET_N,
		C0_DDR_ACT_N		=> C0_DDR_ACT_N,
		C0_DDR_DQ		=> C0_DDR_DQ,
		C0_DDR_DM_N		=> C0_DDR_DM_N,
		C0_DDR_ADR		=> C0_DDR_ADR,
		C0_DDR_BA		=> C0_DDR_BA,
		C0_DDR_BG		=> C0_DDR_BG,
		C0_DDR_CS_N		=> C0_DDR_CS_N,
		C0_DDR_ODT		=> C0_DDR_ODT,
		C0_DDR_CKE		=> C0_DDR_CKE,
		C0_DDR_DQS_T		=> C0_DDR_DQS_T,
		C0_DDR_DQS_C		=> C0_DDR_DQS_C,
		C0_DDR_CK_T		=> C0_DDR_CK_T,
		C0_DDR_CK_C		=> C0_DDR_CK_C,
		C0_UI_CLK		=> c0_ui_clk_s,

		C1_SYS_CLK_P		=> C1_SYS_CLK_P,
		C1_SYS_CLK_N		=> C1_SYS_CLK_N,
		C1_DDR_RESET_N		=> C1_DDR_RESET_N,
		C1_DDR_ACT_N		=> C1_DDR_ACT_N,
		C1_DDR_DQ		=> C1_DDR_DQ,
		C1_DDR_DM_N		=> C1_DDR_DM_N,
		C1_DDR_ADR		=> C1_DDR_ADR,
		C1_DDR_BA		=> C1_DDR_BA,
		C1_DDR_BG		=> C1_DDR_BG,
		C1_DDR_CS_N		=> C1_DDR_CS_N,
		C1_DDR_ODT		=> C1_DDR_ODT,
		C1_DDR_CKE		=> C1_DDR_CKE,
		C1_DDR_DQS_T		=> C1_DDR_DQS_T,
		C1_DDR_DQS_C		=> C1_DDR_DQS_C,
		C1_DDR_CK_T		=> C1_DDR_CK_T,
		C1_DDR_CK_C		=> C1_DDR_CK_C,
		C1_UI_CLK		=> c1_ui_clk_s,
		DDR_INIT_DONE		=> ddr_init_done_s,
-- DDR Arbiter
		DDR_RESET		=> ddr_reset_s,
		APP_RESET		=> ddr_app_reset_s,
		CLK_1MS			=> clk_1ms_s,
		GT_USER_CLK		=> gt_user_clk_s,
		TIMER_VALUE		=> timer_value_s,
		PDW_NO_VALUE		=> pdw_no_value_s(9 downto 0),
		ALIGN_FIFO_FULL		=> alignfifo_full_s,
		ALIGN_FIFO_AFULL	=> alignfifo_afull_s,
		ALIGN_FIFO_AEMPTY	=> alignfifo_aempty_s,
		ALIGN_FIFO_EMPTY	=> alignfifo_empty_s,
		ALIGN_FIFO_DATA		=> alignfifo_data_s,

		DDR_TEST_EN		=> ddr_test_en_s,
		DDR_RD_START		=> ddr_rd_start_s,

		BIT_REG_DATA		=> bit_reg_data_s,
		BIT_DDR_DATA		=> bit_ddr_data_s,
		INTR_STATUS		=> intr_status_s,
		INTR_CH_NO		=> intr_ch_no_s,
		INTR_BUF_NO		=> intr_buf_no_s,
		INTR_PDW_CNT		=> intr_pdw_cnt_s,
		AXI_ERROR		=> axi_error_s,

		ALIGN_FIFO_CLK		=> alignfifo_clk_s,
		ALIGN_FIFO_OE		=> alignfifo_oe_s,
		INTR_FIFO_EMPTY		=> intrfifo_empty_s,
		INTR_FIFO_AEMPTY	=> intrfifo_aempty_s,
		INTR_FIFO_FULL		=> intrfifo_full_s,
		INTR_FIFO_AFULL		=> intrfifo_afull_s
	);

---------------------------------------------------------
-- Local Register Block
---------------------------------------------------------
	register_block : dfb_register
	generic map
	(
		MAJ_VER 	=> MAJ_VER,
		MIN_VER 	=> MIN_VER,
		BD_ID	 	=> BD_ID,
		DEVICE_ID 	=> DEVICE_ID
	)
	port map
	(
		PCIE_PRSTB	 	=> pcie_prstb_s,
		RESET			=> ddr_reset_s,
		MAIN_CLK 		=> clk_100m_s,
	
-- PCIE Interface
		LOCAL_CLK 		=> pcie_local_clk_s,
		LOCAL_EN		=> pcie_local_en_s,
		LOCAL_WE 		=> pcie_local_we_s,
		LOCAL_ADDR 		=> pcie_local_addr_s,
		LOCAL_DIN		=> pcie_local_din_s,
		LOCAL_DOUT 		=> pcie_local_dout_s,
		PCIE_IRQ		=> pcie_irq_s(0),

		GA			=> ga_s,

-- PCIE Local Fifo Interface
		INTR_FIFO_FULL		=> intrfifo_full_s,
		INTR_FIFO_AFULL		=> intrfifo_afull_s,
		INTR_FIFO_AEMPTY	=> intrfifo_aempty_s,
		INTR_FIFO_EMPTY		=> intrfifo_empty_s,
-- Control Signal
		DDR_INIT_DONE		=> ddr_init_done_s,
		AXI_ERROR		=> axi_error_s,

		DDR_TEST_EN		=> ddr_test_en_s,
		GATHER_EN		=> gather_en_s,
		PDW_TEST_EN		=> pdw_test_en_s,
		PDW_TEST_COUNT		=> pdw_test_count_s,
		PDW_TEST_PERIOD		=> pdw_test_period_s,
		DDR_RD_START		=> ddr_rd_start_s,
--
		SW_RESET		=> sw_reset_s,
		BIT_DDR_DATA		=> bit_ddr_data_s,
		BIT_REG_DATA		=> bit_reg_data_s,

		INTR_STATUS		=> intr_status_s,
		INTR_CH_NO		=> intr_ch_no_s,
		INTR_BUF_NO		=> intr_buf_no_s,
		INTR_PDW_CNT		=> intr_pdw_cnt_s,
		TIMER_VALUE		=> timer_value_s,
		PDW_NO_VALUE		=> pdw_no_value_s,

		ALIGN_FIFO_FULL		=> alignfifo_full_s,
		ALIGN_FIFO_AFULL	=> alignfifo_afull_s,
		ALIGN_FIFO_AEMPTY	=> alignfifo_aempty_s,
		ALIGN_FIFO_EMPTY	=> alignfifo_empty_s,

-- Aurora Interface
		GT_TX_START		=> gt_tx_start_s,
		GT_SW_RESET		=> gt_sw_reset_s,
		GT_SW_LOOPBACK		=> gt_sw_loopback_s,
		GT_CRCERR_CNT		=> gt_crcerr_cnt_s,
		GT_HARD_ERR		=> gt_hard_err_s,
		GT_SOFT_ERR		=> gt_soft_err_s,
		GT_LANE_UP		=> gt_lane_up_s,
		GT_CHANNEL_UP		=> gt_channel_up_s,
		GT_TXFIFO_FULL		=> gt_txfifo_full_s,
		GT_TXFIFO_AFULL		=> gt_txfifo_afull_s,
		GT_TXFIFO_EMPTY		=> gt_txfifo_empty_s,
		GT_TXFIFO_AEMPTY	=> gt_txfifo_aempty_s,
		GT_RXFIFO_FULL		=> gt_rxfifo_full_s,
		GT_RXFIFO_AFULL		=> gt_rxfifo_afull_s,
		GT_RXFIFO_EMPTY		=> gt_rxfifo_empty_s,
		GT_RXFIFO_AEMPTY	=> gt_rxfifo_aempty_s,
		GT_RX_DATA		=> gt_rx_data_s
	);

---------------------------------------------------------
-- Aurora Interface
---------------------------------------------------------
	pwr_reset_s	<= not pcie_prstb_s;

	aurora_block : aurora_top
	port map
	(
		PWR_RESET		=> pwr_reset_s,
		APP_RESET		=> app_reset_s,
		CLK_40M			=> clk_40m_s,
	
		GT_REFCLK_P		=> F224_MGT0CLK_P,
		GT_REFCLK_N		=> F224_MGT0CLK_N,

		GT_RX_P			=> F224_GTH0_RX_P,
		GT_RX_N			=> F224_GTH0_RX_N,

		GT_TX_P			=> F224_GTH0_TX_P,
		GT_TX_N			=> F224_GTH0_TX_N,

		GT_TX_START		=> gt_tx_start_s,
		GT_SW_RESET		=> gt_sw_reset_s,
		GT_SW_LOOPBACK		=> gt_sw_loopback_s,

		GATHER_EN		=> gather_en_s,
		PDW_TEST_EN		=> pdw_test_en_s,
		PDW_TEST_COUNT		=> pdw_test_count_s,
		PDW_TEST_PERIOD		=> pdw_test_period_s,

		ALIGN_FIFO_CLK		=> alignfifo_clk_s,
		ALIGN_FIFO_OE		=> alignfifo_oe_s,
		ALIGN_FIFO_FULL		=> alignfifo_full_s,
		ALIGN_FIFO_AFULL	=> alignfifo_afull_s,
		ALIGN_FIFO_AEMPTY	=> alignfifo_aempty_s,
		ALIGN_FIFO_EMPTY	=> alignfifo_empty_s,
		ALIGN_FIFO_DATA		=> alignfifo_data_s,

		GT_RXFIFO_FULL		=> gt_rxfifo_full_s,
		GT_RXFIFO_AFULL		=> gt_rxfifo_afull_s,
		GT_RXFIFO_AEMPTY	=> gt_rxfifo_aempty_s,
		GT_RXFIFO_EMPTY		=> gt_rxfifo_empty_s,
		GT_TXFIFO_FULL		=> gt_txfifo_full_s,
		GT_TXFIFO_AFULL		=> gt_txfifo_afull_s,
		GT_TXFIFO_AEMPTY	=> gt_txfifo_aempty_s,
		GT_TXFIFO_EMPTY		=> gt_txfifo_empty_s,
		GT_CRCERR_CNT		=> gt_crcerr_cnt_s,

		GT_USER_CLK		=> gt_user_clk_s,
		GT_RX_DATA		=> gt_rx_data_s,

		GT_HARD_ERR		=> gt_hard_err_s,
		GT_SOFT_ERR		=> gt_soft_err_s,
		GT_LANE_UP		=> gt_lane_up_s,
		GT_CHANNEL_UP		=> gt_channel_up_s
	);

end dfb_top;
