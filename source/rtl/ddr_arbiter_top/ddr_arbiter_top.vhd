--------------------------------------------------------------------------
-- File        : ddr_arbiter_top.vhd                              
-- Discription : DDR Arbiter Top Code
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
use IEEE.std_logic_arith.all;
use IEEE.std_logic_unsigned.all;

entity ddr_arbiter_top is 
	port
	(
		DDR_RESET		: in	std_logic;
		APP_RESET		: in	std_logic;
		CLK_1MS			: in	std_logic;
		GT_USER_CLK		: in	std_logic;
		DDR0_USER_CLK		: in	std_logic;
		DDR1_USER_CLK		: in	std_logic;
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

-- AXI4 Interface
		M_AXI_AWID		: out	std_logic_vector(3 downto 0);
		M_AXI_AWADDR		: out	std_logic_vector(31 downto 0);
		M_AXI_AWLEN		: out	std_logic_vector(7 downto 0);
		M_AXI_AWSIZE		: out	std_logic_vector(2 downto 0);
		M_AXI_AWBURST		: out	std_logic_vector(1 downto 0);
		M_AXI_AWVALID		: out	std_logic;
		M_AXI_AWREADY		: in	std_logic;
		
		M_AXI_WDATA		: out	std_logic_vector(127 downto 0);
		M_AXI_WSTRB		: out	std_logic_vector(15 downto 0);
		M_AXI_WLAST		: out	std_logic;
		M_AXI_WVALID		: out	std_logic;
		M_AXI_WREADY		: in	std_logic;
		
		M_AXI_BID		: in	std_logic_vector(3 downto 0);
		M_AXI_BRESP		: in	std_logic_vector(1 downto 0);
		M_AXI_BVALID		: in	std_logic;
		M_AXI_BREADY		: out	std_logic;
		
		M_AXI_ARID		: out	std_logic_vector(3 downto 0);
		M_AXI_ARADDR		: out	std_logic_vector(31 downto 0);
		M_AXI_ARLEN		: out	std_logic_vector(7 downto 0);
		M_AXI_ARSIZE		: out	std_logic_vector(2 downto 0);
		M_AXI_ARBURST		: out	std_logic_vector(1 downto 0);
		M_AXI_ARVALID		: out	std_logic;
		M_AXI_ARREADY		: in	std_logic;
		
		M_AXI_RID		: in	std_logic_vector(3 downto 0);
		M_AXI_RDATA		: in	std_logic_vector(127 downto 0);
		M_AXI_RRESP		: in	std_logic_vector(1 downto 0);
		M_AXI_RLAST		: in	std_logic;
		M_AXI_RVALID		: in	std_logic;
		M_AXI_RREADY		: out	std_logic;
		
		AXI_ERROR		: out	std_logic;
--
		ALIGN_FIFO_CLK		: out	std_logic;
		ALIGN_FIFO_OE		: out	std_logic;
		INTR_FIFO_EMPTY		: out	std_logic;
		INTR_FIFO_AEMPTY	: out	std_logic;
		INTR_FIFO_AFULL		: out	std_logic;
		INTR_FIFO_FULL		: out	std_logic
	);
end ddr_arbiter_top;

architecture ddr_arbiter_top of ddr_arbiter_top is

	component axi4_master
	port
	(
		ACLK		: in	std_logic;
		RESET		: in	std_logic;
		WRITE_STATE	: in	std_logic;
		READ_STATE	: in	std_logic;

		CTRL_RDY	: out	std_logic;
	
		DDR_ADDR	: in	std_logic_vector(31 downto 0);
		DDR_WR_DATA	: in	std_logic_vector(127 downto 0);
		DDR_RD_DATA	: out	std_logic_vector(127 downto 0);

		BIT_TEST_EN	: in	std_logic;
		BIT_DDR_DATA	: out	std_logic_vector(31 downto 0);

		--Write Address Channel
		M_AXI_AWID	: out	std_logic_vector(3 downto 0);
		M_AXI_AWADDR	: out	std_logic_vector(31 downto 0);
		M_AXI_AWLEN	: out	std_logic_vector(7 downto 0);
		M_AXI_AWSIZE	: out	std_logic_vector(2 downto 0);
		M_AXI_AWBURST	: out	std_logic_vector(1 downto 0);
		M_AXI_AWVALID	: out	std_logic;
		M_AXI_AWREADY	: in	std_logic;
		
		--Write Data Channel
		M_AXI_WDATA	: out	std_logic_vector(127 downto 0);
		M_AXI_WSTRB	: out	std_logic_vector(15 downto 0);
		M_AXI_WLAST	: out	std_logic;
		M_AXI_WVALID	: out	std_logic;
		M_AXI_WREADY	: in	std_logic;
		
		--Write Response Channel
		M_AXI_BID	: in	std_logic_vector(3 downto 0);
		M_AXI_BRESP	: in	std_logic_vector(1 downto 0);
		M_AXI_BVALID	: in	std_logic;
		M_AXI_BREADY	: out	std_logic;
		
		--Read Address Channel
		M_AXI_ARID	: out	std_logic_vector(3 downto 0);
		M_AXI_ARADDR	: out	std_logic_vector(31 downto 0);
		M_AXI_ARLEN	: out	std_logic_vector(7 downto 0);
		M_AXI_ARSIZE	: out	std_logic_vector(2 downto 0);
		M_AXI_ARBURST	: out	std_logic_vector(1 downto 0);
		M_AXI_ARVALID	: out	std_logic;
		M_AXI_ARREADY	: in	std_logic;
		
		--Read Data Channel
		M_AXI_RID	: in	std_logic_vector(3 downto 0);
		M_AXI_RDATA	: in	std_logic_vector(127 downto 0);
		M_AXI_RRESP	: in	std_logic_vector(1 downto 0);
		M_AXI_RLAST	: in	std_logic;
		M_AXI_RVALID	: in	std_logic;
		M_AXI_RREADY	: out	std_logic;
		
		--Error Flag Output
		AXI_ERROR	: out	std_logic
	);
	end component;

	component align2ddr_1ch_proc
	port
	(
		RESET			: in std_logic;
		CLK_1MS			: in std_logic;		-- timer_clk_1mS
		DDR_USER_CLK		: in std_logic;		-- ddr_clk
		INTR_FIFO_OE		: in std_logic;
		ALIGN2DDR_FIFO_OE	: in std_logic;
		ALIGN_FIFO_EMPTY	: in std_logic;
		ALIGN_FIFO_DATA		: in std_logic_vector(127 downto 0);
		TIMER_VALUE		: in std_logic_vector(31 downto 0);
		PDW_NO_VALUE		: in std_logic_vector(9 downto 0);
		
		ALIGN_FIFO_OE		: out std_logic;
		ALIGN_FIFO_CLK		: out std_logic;
		ALIGN2DDR_FIFO_EMPTY	: out std_logic;
		ALIGN2DDR_FIFO_AEMPTY	: out std_logic;
		ALIGN2DDR_FIFO_FULL	: out std_logic;
		ALIGN2DDR_FIFO_AFULL	: out std_logic;
		INTR_FIFO_EMPTY		: out std_logic;
		INTR_FIFO_AEMPTY	: out std_logic;
		INTR_FIFO_FULL		: out std_logic;
		INTR_FIFO_AFULL		: out std_logic;
		INTR_FIFO_DATA		: out std_logic_vector(31 downto 0);
		ALIGN2DDR_FIFO_DATA	: out std_logic_vector(155 downto 0)
	);
	end component;

	component ddr_arbiter_proc
	port
	(
		APP_RESET		: in	std_logic;
		CLK_1MS			: in	std_logic;
		DDR_USER_CLK		: in	std_logic;
		DDR_CTRL_RDY		: in	std_logic;
		INTR_FIFO_EMPTY		: in	std_logic;
		INTR_FIFO_DATA		: in	std_logic_vector(31 downto 0);
		ALIGN2DDR_FIFO_EMPTY	: in	std_logic;
		ALIGN2DDR_FIFO_DATA	: in	std_logic_vector(155 downto 0);
		DDR_TEST_EN		: in	std_logic;
		DDR_RD_START		: in	std_logic;
		BIT_REG_DATA		: in	std_logic_vector(31 downto 0);

		BIT_TEST_EN		: out	std_logic;
		DDR_RD_STATE		: out	std_logic;
		DDR_WR_STATE		: out	std_logic;
		ALIGN2DDR_FIFO_OE	: out	std_logic;
		INTR_FIFO_OE		: out	std_logic;
		INTR_STATUS		: out	std_logic_vector(3 downto 0);
		INTR_CH_NO		: out	std_logic_vector(8 downto 0);		-- 512
		INTR_BUF_NO		: out	std_logic_vector(8 downto 0);		-- 512
		INTR_PDW_CNT		: out	std_logic_vector(9 downto 0);		-- 1024
		CTRL_PDW_ADDR		: out	std_logic_vector(31 downto 0);
		CTRL_PDW_DATA		: out	std_logic_vector(127 downto 0)
	);
	end component;

	signal ctrl_wr_state_s		: std_logic;
	signal ctrl_rd_state_s		: std_logic;
	signal ctrl_rdy_s		: std_logic;
	signal pdw_addr_s		: std_logic_vector(31 downto 0);
	signal pdw_data_s		: std_logic_vector(127 downto 0);
	signal ddr_rd_data_s		: std_logic_vector(127 downto 0);

	signal intrfifo_empty_s		: std_logic;
	signal intrfifo_aempty_s	: std_logic;
	signal intrfifo_afull_s		: std_logic;
	signal intrfifo_full_s		: std_logic;
	signal intrfifo_oe_s		: std_logic;
	signal intrfifo_data_s		: std_logic_vector(31 downto 0);

	signal alignintr_fifo_clk_s	: std_logic;

	signal align2ddr_fifo_empty_s	: std_logic;
	signal align2ddr_fifo_aempty_s	: std_logic;
	signal align2ddr_fifo_afull_s	: std_logic;
	signal align2ddr_fifo_full_s	: std_logic;
	signal align2ddr_fifo_oe_s	: std_logic;
	signal align2ddr_fifo_data_s	: std_logic_vector(155 downto 0);

	signal bit_testen_s		: std_logic;

begin

------------------------------------------------------------------
-- DDR Control
------------------------------------------------------------------
	align2ddr_proc_blcok : align2ddr_1ch_proc
	port map
	(
		RESET			=> APP_RESET,
		CLK_1MS			=> CLK_1MS,
		DDR_USER_CLK		=> DDR0_USER_CLK,
		INTR_FIFO_OE		=> intrfifo_oe_s,
		ALIGN2DDR_FIFO_OE	=> align2ddr_fifo_oe_s,
		ALIGN_FIFO_EMPTY	=> ALIGN_FIFO_EMPTY,
		ALIGN_FIFO_DATA		=> ALIGN_FIFO_DATA,
		TIMER_VALUE		=> TIMER_VALUE,
		PDW_NO_VALUE		=> PDW_NO_VALUE,

		ALIGN_FIFO_OE		=> ALIGN_FIFO_OE,
		ALIGN_FIFO_CLK		=> ALIGN_FIFO_CLK,
		ALIGN2DDR_FIFO_EMPTY	=> align2ddr_fifo_empty_s,
		ALIGN2DDR_FIFO_AEMPTY	=> align2ddr_fifo_aempty_s,
		ALIGN2DDR_FIFO_AFULL	=> align2ddr_fifo_afull_s,
		ALIGN2DDR_FIFO_FULL	=> align2ddr_fifo_full_s,
		INTR_FIFO_EMPTY		=> intrfifo_empty_s,
		INTR_FIFO_AEMPTY	=> intrfifo_aempty_s,
		INTR_FIFO_AFULL		=> intrfifo_afull_s,
		INTR_FIFO_FULL		=> intrfifo_full_s,
		INTR_FIFO_DATA		=> intrfifo_data_s,
		ALIGN2DDR_FIFO_DATA	=> align2ddr_fifo_data_s
	);

	ddr_arbiter_block : ddr_arbiter_proc
	port map
	(
		APP_RESET		=> APP_RESET,
		CLK_1MS			=> CLK_1MS,
		DDR_USER_CLK		=> DDR0_USER_CLK,
		DDR_CTRL_RDY		=> ctrl_rdy_s,
		INTR_FIFO_EMPTY		=> intrfifo_empty_s,
		INTR_FIFO_DATA		=> intrfifo_data_s,
		ALIGN2DDR_FIFO_EMPTY	=> align2ddr_fifo_empty_s,
		ALIGN2DDR_FIFO_DATA	=> align2ddr_fifo_data_s,
		DDR_TEST_EN		=> DDR_TEST_EN,
		DDR_RD_START		=> DDR_RD_START,
		BIT_REG_DATA		=> BIT_REG_DATA,

		BIT_TEST_EN		=> bit_testen_s,
		DDR_RD_STATE		=> ctrl_rd_state_s,
		DDR_WR_STATE		=> ctrl_wr_state_s,
		ALIGN2DDR_FIFO_OE	=> align2ddr_fifo_oe_s,
		INTR_FIFO_OE		=> intrfifo_oe_s,
		INTR_STATUS		=> INTR_STATUS,
		INTR_CH_NO		=> INTR_CH_NO,
		INTR_BUF_NO		=> INTR_BUF_NO,
		INTR_PDW_CNT		=> INTR_PDW_CNT,
		CTRL_PDW_ADDR		=> pdw_addr_s,
		CTRL_PDW_DATA		=> pdw_data_s
	);

	INTR_FIFO_EMPTY		<= intrfifo_empty_s;
	INTR_FIFO_AEMPTY	<= intrfifo_aempty_s;
	INTR_FIFO_FULL		<= intrfifo_full_s;
	INTR_FIFO_AFULL		<= intrfifo_afull_s;

	ddr_axi4_master_block : axi4_master
	port map
	(
		ACLK			=> DDR0_USER_CLK,
		RESET			=> APP_RESET,
		WRITE_STATE		=> ctrl_wr_state_s,
		READ_STATE		=> ctrl_rd_state_s,

		CTRL_RDY		=> ctrl_rdy_s,
	
		DDR_ADDR		=> pdw_addr_s,
		DDR_WR_DATA		=> pdw_data_s,
		DDR_RD_DATA		=> ddr_rd_data_s,

		BIT_TEST_EN		=> bit_testen_s,
		BIT_DDR_DATA		=> BIT_DDR_DATA,

		--Write Address Channel
		M_AXI_AWID		=> M_AXI_AWID,
		M_AXI_AWADDR		=> M_AXI_AWADDR,
		M_AXI_AWLEN		=> M_AXI_AWLEN,
		M_AXI_AWSIZE		=> M_AXI_AWSIZE,
		M_AXI_AWBURST		=> M_AXI_AWBURST,
		M_AXI_AWVALID		=> M_AXI_AWVALID,
		M_AXI_AWREADY		=> M_AXI_AWREADY,
		
		--Write Data Channel
		M_AXI_WDATA		=> M_AXI_WDATA,
		M_AXI_WSTRB		=> M_AXI_WSTRB,
		M_AXI_WLAST		=> M_AXI_WLAST,
		M_AXI_WVALID		=> M_AXI_WVALID,
		M_AXI_WREADY		=> M_AXI_WREADY,
		
		--Write Response Channel
		M_AXI_BID		=> M_AXI_BID,
		M_AXI_BRESP		=> M_AXI_BRESP,
		M_AXI_BVALID		=> M_AXI_BVALID,
		M_AXI_BREADY		=> M_AXI_BREADY,
		
		--Read Address Channel
		M_AXI_ARID		=> M_AXI_ARID,
		M_AXI_ARADDR		=> M_AXI_ARADDR,
		M_AXI_ARLEN		=> M_AXI_ARLEN,
		M_AXI_ARSIZE		=> M_AXI_ARSIZE,
		M_AXI_ARBURST		=> M_AXI_ARBURST,
		M_AXI_ARVALID		=> M_AXI_ARVALID,
		M_AXI_ARREADY		=> M_AXI_ARREADY,
		
		--Read Data Channel
		M_AXI_RID		=> M_AXI_RID,
		M_AXI_RDATA		=> M_AXI_RDATA,
		M_AXI_RRESP		=> M_AXI_RRESP,
		M_AXI_RLAST		=> M_AXI_RLAST,
		M_AXI_RVALID		=> M_AXI_RVALID,
		M_AXI_RREADY		=> M_AXI_RREADY,
		
		--Error Flag Output
		AXI_ERROR		=> AXI_ERROR
	);

end ddr_arbiter_top;
