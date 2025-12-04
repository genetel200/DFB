--------------------------------------------------------------------------
-- File        : dfb_register.vhd                              
-- Discription : DFB FPGA Register Code
-- Version     : 2024/06/20 - Rev. 1.0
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

entity dfb_register is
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
---
		DDR_INIT_DONE		: in	std_logic_vector(1 downto 0);
		AXI_ERROR		: in	std_logic;

		DDR_TEST_EN		: out	std_logic;
		GATHER_EN		: out	std_logic;
		PDW_TEST_EN		: out	std_logic;
		PDW_TEST_COUNT		: out	std_logic_vector(15 downto 0);
		PDW_TEST_PERIOD		: out	std_logic_vector(15 downto 0);
		DDR_RD_START		: out 	std_logic; 
---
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
end dfb_register;

architecture dfb_register of dfb_register is
	
	constant low_c 			: std_logic_vector(31 downto 0) := (others => '0');
	signal reg_we_s			: std_logic_vector(31 downto 0);

	signal reg_din_s		: std_logic_vector(31 downto 0);

	signal local_addr_s		: std_logic_vector(15 downto 0);
	signal local_dout_s 		: std_logic_vector(31 downto 0);
	signal reg_x0000_s 		: std_logic_vector(31 downto 0);
	signal reg_x0004_s 		: std_logic_vector(31 downto 0);
	signal reg_x0008_s 		: std_logic;
	signal reg_x000c_s 		: std_logic_vector(4 downto 0);
	signal reg_x0010_s 		: std_logic_vector(4 downto 0);
	signal reg_x0014_s 		: std_logic_vector(4 downto 0);
	signal reg_x0018_s 		: std_logic_vector(31 downto 0);
	signal reg_x001c_s 		: std_logic;
	signal reg_x0020_s 		: std_logic_vector(3 downto 0);
	signal reg_x0024_s 		: std_logic;
	signal reg_x0028_s 		: std_logic_vector(15 downto 0);
	signal reg_x002c_s 		: std_logic_vector(15 downto 0);
	signal reg_x0030_s 		: std_logic_vector(31 downto 0);
	signal reg_x0034_s 		: std_logic_vector(15 downto 0);
	signal reg_x0038_s 		: std_logic_vector(9 downto 0);
	signal reg_x003c_s 		: std_logic_vector(31 downto 0);
	signal reg_x0040_s 		: std_logic_vector(31 downto 0);
	signal reg_x0044_s 		: std_logic_vector(4 downto 0);
	signal reg_x0048_s 		: std_logic_vector(31 downto 0);
	signal reg_x004c_s 		: std_logic_vector(31 downto 0);
	signal reg_x0050_s 		: std_logic_vector(31 downto 0);
	signal reg_x0054_s 		: std_logic_vector(31 downto 0);
	signal reg_x0058_s 		: std_logic_vector(31 downto 0);
	signal reg_x005c_s 		: std_logic_vector(31 downto 0);
	signal reg_x0060_s 		: std_logic;

	signal axi_errcnt_s 		: std_logic_vector(31 downto 0);
	signal sw_reset_s		: std_logic;
	signal sw_rst_d1_s		: std_logic;
	signal sw_rstclr_s		: std_logic;
	signal reg3_we0_s		: std_logic;
	signal reg3_we1_s		: std_logic;
	signal pdwover_int_s		: std_logic;
	signal pdw512_int_s		: std_logic;
	signal timeover_int_s		: std_logic;
	signal timer_int_s		: std_logic;
	signal test_int_clr_s		: std_logic;
	signal test_int_d1_s		: std_logic;
	signal sw_test_int_s		: std_logic;
	signal test_int_s		: std_logic;
	signal int_status_s		: std_logic_vector(4 downto 0);
	signal int_req_s		: std_logic;

	signal dma_rdstart_d0_s		: std_logic;
	signal dma_rdstart_clr_s	: std_logic;

	signal dpram_douta_s		: std_logic_vector(31 downto 0);
	signal addr_cnt_s		: integer := 49;
	signal dpram_enb_s		: std_logic;
	signal dpram_web_s		: std_logic_vector(3 downto 0);
	signal dpram_addrb_s		: std_logic_vector(15 downto 0);
	signal dpram_dinb_s		: std_logic_vector(31 downto 0);
	signal dpram_doutb_s		: std_logic_vector(31 downto 0);

begin
------------------------------------------------------------------------
-- PCIe bus write operation
------------------------------------------------------------------------
	local_addr_s <= "00" & LOCAL_ADDR(15 downto 2);

	process(PCIE_PRSTB,LOCAL_CLK)
	begin
		if PCIE_PRSTB = '0' then
			reg_we_s	<= (others => '0');
		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
	--		for i in 0 to 1600 loop
			for i in 0 to 31 loop
			if LOCAL_EN = '1' then
				if LOCAL_WE = x"F" and unsigned(local_addr_s) = i then
					reg_we_s(i)	<= '1';
				else
					reg_we_s(i)	<= '0';
				end if;
			else
				reg_we_s(i)	<= '0';
			end if;
			end loop;
		end if;
	end process;
	
-- Register Data Input
	process(PCIE_PRSTB,LOCAL_CLK)
	begin
		if PCIE_PRSTB = '0' then
			reg_din_s	<= (others => '0');
		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
			reg_din_s	<= LOCAL_DIN;
		end if;
	end process;

------------------------------------------------------------------------
-- Local Registers
------------------------------------------------------------------------
------------------------------------------------------------------------
-- Address : 0x0000
-- Description : FPGA Device ID Register
------------------------------------------------------------------------
	process(LOCAL_CLK)
	begin
		if LOCAL_CLK'event and LOCAL_CLK = '1' then
			reg_x0000_s	<= DEVICE_ID;
		end if;
	end process;

--	process(RESET,LOCAL_CLK)
--	begin
--		if RESET = '1' then
--			reg_x0000_s	<= device_id_s;
--		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
--			if reg_we_s(0) = '1' then
--				reg_x0000_s	<= reg_din_s;
--			end if;
--		end if;
--	end process;

	BIT_REG_DATA	<= reg_x0000_s;

------------------------------------------------------------------------
-- Address : 0x0004
-- Description : FPGA Version Information Register
-- [31:24] - Major Version
-- [23:16] - Minor Version
-- [15:8]  - BD ID
-- [7:0]   - GA
------------------------------------------------------------------------
	process(LOCAL_CLK)
	begin
		if LOCAL_CLK'event and LOCAL_CLK = '1' then
			reg_x0004_s	<= MAJ_VER & MIN_VER & x"0" & BD_ID & "00" & GA;
		end if;
	end process;

------------------------------------------------------------------------
-- Address : 0x0008
-- Description : FPGA Software Reset Control Register
-- [0]     - Application Reset(0 : Normal, 1 : Reset(Auto Clear))
------------------------------------------------------------------------
	process(PCIE_PRSTB,LOCAL_CLK,sw_rstclr_s)
	begin
		if PCIE_PRSTB = '0' or sw_rstclr_s = '1' then
			sw_reset_s	<= '0';
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(2) = '1' then
				sw_reset_s	<= reg_din_s(0);
			end if;
		end if;
	end process;
	
	process(PCIE_PRSTB,LOCAL_CLK)
	begin
		if PCIE_PRSTB = '0' then
			sw_rst_d1_s	<= '0';
			sw_rstclr_s	<= '0';
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			sw_rst_d1_s	<= sw_reset_s;
			sw_rstclr_s	<= sw_rst_d1_s;
		end if;
	end process;
	
	reg_x0008_s	<= sw_reset_s;
	SW_RESET	<= sw_reset_s;

------------------------------------------------------------------------
-- Address : 0x000C
-- Description : Interrupt Status & Clear Register
-- [0]     - PDW Over Interrupt(1 : Event(Write Clear), 0 : Normal)
-- [1]     - Time Out Interrupt(1 : Event(write Clear), 0 : Normal) 
-- [3:2]   - Not Used
-- [4]     - Test Interrupt(1 : Event(write Clear), 0 : Normal)
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK,reg3_we1_s)
	begin
		if (RESET = '1') or (reg3_we1_s = '1') then
			reg_x000c_s	<= (others => '0');
		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
			if reg_we_s(3) = '1' then
				reg_x000c_s	<= reg_din_s(4 downto 0);
			end if;
		end if;
	end process;
	
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg3_we0_s	<= '0';
			reg3_we1_s	<= '0';
		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
			reg3_we0_s	<= reg_we_s(3);
			reg3_we1_s	<= reg3_we0_s;
		end if;
	end process;
	
-- PDW 512 Interrupt 
	pdwover_int_s	<= INTR_STATUS(0);
	
	process(RESET,reg_x0014_s,reg_x000c_s,pdwover_int_s)
	begin
		if (RESET = '1') or (reg_x0014_s(0) = '0') or (reg_x000c_s(0) = '1') then
			pdw512_int_s	<= '0';
		elsif pdwover_int_s'event and pdwover_int_s = '1' then
			pdw512_int_s	<= '1';
		end if;
	end process;
	
-- Timer Out Interrupt
	timeover_int_s	<= INTR_STATUS(1);
	
	process(RESET,reg_x0014_s,reg_x000c_s,timeover_int_s)
	begin
		if (RESET = '1') or (reg_x0014_s(1) = '0') or (reg_x000c_s(1) = '1') then
			timer_int_s	<= '0';
		elsif timeover_int_s'event and timeover_int_s = '1' then
			timer_int_s	<= '1';
		end if;
	end process;
	
-- Test Interrupt
	process(RESET,reg_x0014_s,reg_x000c_s,sw_test_int_s)
	begin
		if (RESET = '1') or (reg_x0014_s(4) = '0') or (reg_x000c_s(4) = '1') then
			test_int_s	<= '0';
		elsif sw_test_int_s'event and sw_test_int_s = '1' then
			test_int_s	<= '1';
		end if;
	end process;
	
	int_status_s	<= test_int_s & "00" & timer_int_s & pdw512_int_s;
	int_req_s	<= (int_status_s(4) and not reg_x0010_s(4)) or
			   (int_status_s(3) and not reg_x0010_s(3)) or
			   (int_status_s(2) and not reg_x0010_s(2)) or
			   (int_status_s(1) and not reg_x0010_s(1)) or
			   (int_status_s(0) and not reg_x0010_s(0));
	
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			PCIE_IRQ	<= '0';
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			PCIE_IRQ	<= int_req_s;
		end if;
	end process;
	
------------------------------------------------------------------------
-- Address : 0x0010
-- Description : Interrupt Mask Register(0x00000000)
-- [0]     - PDW Over Interrupt(1 : Mask, 0 : None)
-- [1]     - Time Out Interrupt(1 : Mask, 0 : None) 
-- [3:2]   - Not Used
-- [4]     - Test Interrupt(1 : Mask, 0 : None)
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0010_s	<= (others => '0');
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(4) = '1' then
				reg_x0010_s	<= reg_din_s(4 downto 0);
			end if;
		end if;
	end process;
	
------------------------------------------------------------------------
-- Address : 0x0014
-- Description : Interrupt Enable Register(0x0000_001F)
-- [0]     - PDW Over Interrupt(1 : Enable, 0 : Disable)
-- [1]     - Time Out Interrupt(1 : Enable, 0 : Disable) 
-- [3:2]   - Not Used
-- [4]     - Test Interrupt(1 : Enable, 0 : Disable)
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0014_s	<= (others => '1');
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(5) = '1' then
				reg_x0014_s	<= reg_din_s(4 downto 0);
			end if;
		end if;
	end process;

------------------------------------------------------------------------
-- Address : 0x018
-- Description : FPGA Internal FIFOs Status Register(0x0000_0000)
-- [0]     - Interrupt FIFO Empty
-- [1]     - Interrupt FIFO Almost Empty
-- [2]     - Interrupt FIFO Almost Full
-- [3]     - Align PDW Fifo Empty
-- [4]     - Align PDW Fifo Almost Empty
-- [5]     - Align PDW Fifo Almost Full
-- [6]     - Align PDW Fifo Full
-- [7]     - Aurora Rx Fifo Empty
-- [8]     - Aurora Rx Fifo Almost Empty
-- [9]     - Aurora Rx Fifo Almost Full
-- [10]    - Aurora Rx Fifo Full
-- [11]    - Aurora Tx Fifo Empty
-- [12]    - Aurora Tx Fifo Almost Empty
-- [13]    - Aurora Tx Fifo Almost Full
-- [15]    - Aurora Tx Fifo Full
-- [31:16] - Not Used
------------------------------------------------------------------------
	reg_x0018_s	<= x"0000" &
		           GT_TXFIFO_FULL & GT_TXFIFO_AFULL & GT_TXFIFO_AEMPTY & GT_TXFIFO_EMPTY &
		           GT_RXFIFO_FULL & GT_RXFIFO_AFULL & GT_RXFIFO_AEMPTY & GT_RXFIFO_EMPTY &
		           ALIGN_FIFO_FULL & ALIGN_FIFO_AFULL & ALIGN_FIFO_AEMPTY & ALIGN_FIFO_EMPTY &
			   INTR_FIFO_FULL & INTR_FIFO_AFULL & INTR_FIFO_AEMPTY & INTR_FIFO_EMPTY; 

------------------------------------------------------------------------
-- Address : 0x01C
-- Description : AXI Bus Error Counter Value Register(0x0000_0000)
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x001c_s	<= '0';
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(7) = '1' then
				reg_x001c_s	<= reg_din_s(0);
			end if;
		end if;
	end process;

	process(RESET,AXI_ERROR,reg_x001c_s)
	begin
		if (RESET = '1') or (reg_x001c_s = '1') then
			axi_errcnt_s	<= (others => '0');
		elsif (AXI_ERROR'event and AXI_ERROR = '1') then
			axi_errcnt_s	<= axi_errcnt_s + 1;
		end if;
	end process;

------------------------------------------------------------------------
-- Address : 0x0020
-- Description : FPGA Mode Control Register(0x0000_0000)
-- [0]     - DDR Test Enable
-- [1]     - PDW Test Enable
-- [2]     - Not Used
-- [3]     - Test Interrupt(1 : Interrupt , 0 : Normal)
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0020_s(2 downto 0)	<= (others => '0');
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(8) = '1' then
				reg_x0020_s(2 downto 0)	<= reg_din_s(2 downto 0);
			end if;
		end if;
	end process;

	DDR_TEST_EN	<= reg_x0020_s(0);
	PDW_TEST_EN	<= reg_x0020_s(1);
	
	process(PCIE_PRSTB,LOCAL_CLK,test_int_clr_s)
	begin
		if PCIE_PRSTB = '0' or test_int_clr_s = '1' then
			reg_x0020_s(3)	<= '0';
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(8) = '1' then
				reg_x0020_s(3)	<= reg_din_s(3);
			end if;
		end if;
	end process;
	
	sw_test_int_s	<= reg_x0020_s(3);

	process(PCIE_PRSTB,LOCAL_CLK)
	begin
		if PCIE_PRSTB = '0' then
			test_int_d1_s	<= '0';
			test_int_clr_s	<= '0';
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			test_int_d1_s	<= sw_test_int_s;
			test_int_clr_s	<= test_int_d1_s;
		end if;
	end process;

------------------------------------------------------------------------
-- Address : 0x0024
-- Description : DDR Start Control Register(0x0000_0000)
-- [0]    - DDR Read Start(DDR Read시 0임을 확인후 '1' 쓰기
--	    (Length만큼 읽으면 Clear 해줘야함)
--          '1'로 써줘야 현재의 Interrupt Ch,Buf,PDW갯수가 갱신됨
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0024_s	<= '0';
		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
			if reg_we_s(9) = '1' then
				reg_x0024_s	<= reg_din_s(0);
			end if;
		end if;
	end process;

	DDR_RD_START		<= reg_x0024_s;

------------------------------------------------------------------------
-- Address : 0x0028
-- Description : PDW Test Count Register(0x0000_0001)
-- [15:0]  - PDW Test Count Value(buffer Number와 동일)
--	     0x0020(1) = 1일때 만 적용됨
--	     PDW = Value * 512
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0028_s	<= x"0001";
		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
			if reg_we_s(10) = '1' then
				reg_x0028_s	<= reg_din_s(15 downto 0);
			end if;
		end if;
	end process;

	PDW_TEST_COUNT	<= reg_x0028_s;

------------------------------------------------------------------------
-- Address : 0x002C
-- Description : PDW Test Period Register(0x0000_FFFF)
-- [15:0]  - PDW Test Period Value
--	     0x0020(1) = 1일때 만 적용됨
--	     PDW 발생 주기(nS) = Value * 10 
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x002c_s	<= (others => '1');
		elsif LOCAL_CLK'event and LOCAL_CLK = '1' then
			if reg_we_s(11) = '1' then
				reg_x002c_s	<= reg_din_s(15 downto 0);
			end if;
		end if;
	end process;

	PDW_TEST_PERIOD	<= reg_x002c_s;

------------------------------------------------------------------------
-- Address : 0x0030
-- Description : Time Out Value Register(0x0000_00C8)
-- [31:0]  - Time Out Value
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0030_s	<= x"000000C8";
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(12) = '1' then
				reg_x0030_s	<= reg_din_s;
			end if;
		end if;
	end process;
	
	TIMER_VALUE	<= reg_x0030_s;
	
------------------------------------------------------------------------
-- Address : 0x0034
-- Description : PDW Number Value Register(0x0000_0200)
-- [15:0]  - PDW Number Value
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0034_s	<= x"0200";
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(13) = '1' then
				reg_x0034_s	<= reg_din_s(15 downto 0);
			end if;
		end if;
	end process;
	
	PDW_NO_VALUE	<= reg_x0034_s;
	
------------------------------------------------------------------------
-- Address : 0x0038
-- Description : PDW Data Count Register(0x0000_0000)
-- [9:0]  - PDW Data Count
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0038_s	<= (others => '0');
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if (reg_x0014_s(0) = '1') or (reg_x0014_s(1) = '1') then
				reg_x0038_s	<= INTR_PDW_CNT;
			else
				reg_x0038_s	<= (others => '0');
			end if;
		end if;
	end process;
	
------------------------------------------------------------------------
-- Address : 0x003C
-- Description : PDW Channel/Buffer Register
-- [9:0]   - Current Buffer Number
-- [24:16] - Current Channel Number
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x003c_s	<= (others => '0');
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if (reg_x0014_s(0) = '1') or (reg_x0014_s(1) = '1') then
				reg_x003c_s	<=  low_c(15 downto 9) & INTR_CH_NO &
	 					    low_c(15 downto 9) & INTR_BUF_NO;
			else
				reg_x003c_s	<= (others => '0');
			end if;
		end if;
	end process;
	
------------------------------------------------------------------------
-- Address : 0x0040
-- Description : DDR BIT Data Register(0x0000_0000)
-- [31:0]  - DDR BIT Data 
------------------------------------------------------------------------
	reg_x0040_s	<= BIT_DDR_DATA;

------------------------------------------------------------------------
-- Address : 0x0044
-- Description : Aurora Control Register(0x0000_0000)
-- [0]     - Aurora TX Start(1 : Start, 0 : Disable)
-- [1]     - Aurora Reset(1 : Reset, 0 : Normal)
-- [4:2]   - Aurora Loopback
-- [31:5]  - Not Used
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0044_s	<= (others => '0');
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(17) = '1' then
				reg_x0044_s	<= reg_din_s(4 downto 0);
			end if;
		end if;
	end process;

	GT_TX_START	<= reg_x0044_s(0);
	GT_SW_RESET	<= reg_x0044_s(1);
	GT_SW_LOOPBACK	<= reg_x0044_s(4 downto 2);

------------------------------------------------------------------------
-- Address : 0x0048
-- Description : Aurora Status Register(0x0000_0000)
-- [0]     - Aurora Channel Up
-- [1]     - Aurora Lane Up
-- [2]     - Aurora Soft Error
-- [3]     - Aurora Hard Error
-- [15:4]  - Not Used
-- [23:16] - Aurora CRC Error Count
-- [31:24] - Not Used
------------------------------------------------------------------------
	reg_x0048_s(31 downto 30)	<= DDR_INIT_DONE(1 downto 0);
	reg_x0048_s(29 downto 24)	<= (others => '0');
	reg_x0048_s(23 downto 16)	<= GT_CRCERR_CNT;
	reg_x0048_s(15 downto 4)	<= (others => '0');
	reg_x0048_s(3)			<= GT_HARD_ERR;
	reg_x0048_s(2)			<= GT_SOFT_ERR;
	reg_x0048_s(1)			<= GT_LANE_UP;
	reg_x0048_s(0)			<= GT_CHANNEL_UP;

------------------------------------------------------------------------
-- Address : 0x004C
-- Description : Not Used
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x004c_s	<= (others => '0');
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(19) = '1' then
				reg_x004c_s	<= reg_din_s;
			end if;
		end if;
	end process;
	
------------------------------------------------------------------------
-- Address : 0x0050 ~ 0x005C
-- Description : Aurora Receive Data
------------------------------------------------------------------------
	reg_x0050_s	<= GT_RX_DATA(31 downto 0);
	reg_x0054_s	<= GT_RX_DATA(63 downto 32);
	reg_x0058_s	<= GT_RX_DATA(95 downto 64);
	reg_x005c_s	<= GT_RX_DATA(127 downto 96);

------------------------------------------------------------------------
-- Address : 0x0060
-- Description : Aurora Status Register(0x0000_0001)
-- [0]     - PDW Gather Enable
-- [31:1]  - Not Used
------------------------------------------------------------------------
	process(RESET,LOCAL_CLK)
	begin
		if RESET = '1' then
			reg_x0060_s	<= '0';
		elsif (LOCAL_CLK'event and LOCAL_CLK = '1') then
			if reg_we_s(24) = '1' then
				reg_x0060_s	<= reg_din_s(0);
			end if;
		end if;
	end process;

	GATHER_EN	<= reg_x0060_s;	

------------------------------------------------------------------------
-- Address : 0x0064 ~ 0x007C
-- Description : Not Used
------------------------------------------------------------------------

------------------------------------------------------------------------
-- Address : 0x0080 ~ 
-- Description : PDW Front/1st Filter Mask
------------------------------------------------------------------------

------------------------------------------------------------------------
-- PCIe bus read operation
------------------------------------------------------------------------
	process(LOCAL_CLK)
	begin
		if LOCAL_CLK'event and LOCAL_CLK ='1' then
			if (LOCAL_EN = '1') and (LOCAL_WE = x"0") then
				case LOCAL_ADDR is
				when x"0000"	=> local_dout_s	<= reg_x0000_s;
				when x"0004"	=> local_dout_s	<= reg_x0004_s;
				when x"0008"	=> local_dout_s	<= low_c(31 downto 1) & reg_x0008_s;
				when x"000C"	=> local_dout_s	<= low_c(31 downto 5) & int_status_s;
				when x"0010"	=> local_dout_s	<= low_c(31 downto 5) & reg_x0010_s;
				when x"0014"	=> local_dout_s	<= low_c(31 downto 5) & reg_x0014_s;
				when x"0018"	=> local_dout_s	<= reg_x0018_s;
				when x"001C"	=> local_dout_s	<= axi_errcnt_s;
				when x"0020"	=> local_dout_s	<= low_c(31 downto 4) & reg_x0020_s;
				when x"0024"	=> local_dout_s	<= low_c(31 downto 1) & reg_x0024_s;
				when x"0028"	=> local_dout_s	<= low_c(31 downto 16) & reg_x0028_s;
				when x"002C"	=> local_dout_s	<= low_c(31 downto 16) & reg_x002c_s;
				when x"0030"	=> local_dout_s	<= reg_x0030_s;
				when x"0034"	=> local_dout_s	<= low_c(31 downto 16) & reg_x0034_s;
				when x"0038"	=> local_dout_s	<= low_c(31 downto 10) & reg_x0038_s;
				when x"003C"	=> local_dout_s	<= reg_x003c_s;
				when x"0040"	=> local_dout_s	<= reg_x0040_s;
				when x"0044"	=> local_dout_s	<= low_c(31 downto 5) & reg_x0044_s;
				when x"0048"	=> local_dout_s	<= reg_x0048_s;
				when x"004C"	=> local_dout_s	<= reg_x004c_s;
				when x"0050"	=> local_dout_s	<= reg_x0050_s;
				when x"0054"	=> local_dout_s	<= reg_x0054_s;
				when x"0058"	=> local_dout_s	<= reg_x0058_s;
				when x"005C"	=> local_dout_s	<= reg_x005c_s;
				when x"0060"	=> local_dout_s	<= low_c(31 downto 1) & reg_x0060_s;
				when others 	=> local_dout_s	<= (others => '0');
				end case;
			else
				local_dout_s	<= (others => '0');
			end if;
		end if;
	end process;

	LOCAL_DOUT	<= local_dout_s;

end dfb_register;
