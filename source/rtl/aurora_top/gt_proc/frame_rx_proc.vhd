--------------------------------------------------------------------------
-- File        : frame_rx_proc.vhd                              
-- Discription : Aurora Frame Rx Processor Code
-- Version     : 2025/07/10 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.07.10
--         Discript    : GT Transmit Process
--                     |  TX_DATA    |
--                     | x"5AA5A55A" | Header
--                     |   (127:96)  | PDW Data
--                     |   (95:54)   | PDW Data
--                     |   (63:32)   | PDW Data
--                     |   (31:0)    | PDW Data
--                     |   CRC32     | CRC-32
--                     | x"00000000" | Null
--                     | x"FFFFFFFF" | Null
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

entity frame_rx_proc is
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
		FM_RXFIFO_AEMPTY	: out	std_logic;
		FM_RXFIFO_EMPTY		: out	std_logic;

		M_AXI_RX_TVALID		: in	std_logic;
		M_AXI_RX_TDATA		: in	std_logic_vector(31 downto 0);

		CRC_ERR_CNT		: out	std_logic_vector(7 downto 0)	-- CRC Error Count Value Output
	);
end frame_rx_proc;

architecture frame_rx_proc of frame_rx_proc is
	
	type state_type is 
	(
		S0,S1,S2,S3,S4,S5,S6,S7,S8,S9,
		S10,S11,S12,S13,S14
	);
	signal state_s	: state_type;

	component afifo_1kx128
	port
	(
		WR_CLK		: in	std_logic;
		RD_CLK		: in	std_logic;
		RST		: in	std_logic;
		WR_EN		: in	std_logic;
		RD_EN		: in	std_logic;
		DIN		: in	std_logic_vector(127 downto 0);

		DOUT		: out 	std_logic_vector(127 downto 0);
		ALMOST_FULL	: out 	std_logic;
		PROG_FULL	: out 	std_logic;
		FULL		: out 	std_logic;
		ALMOST_EMPTY	: out 	std_logic;
		EMPTY		: out 	std_logic
	);
	end component;

	component crc32_proc
	port
	(
		RESET		: in	std_logic;
		MAIN_CLK	: in	std_logic;
		CRC_EN		: in	std_logic;
		CRC_CHK		: in	std_logic;
		DATA_IN		: in	std_logic_vector(31 downto 0);
	
		CRC_FAIL	: out	std_logic;
		CRC_RESULT	: out	std_logic_vector(31 downto 0)
	);
	end component;

	signal fifo_we_s	: std_logic;
	signal fifo_full_s 	: std_logic;
	signal fifo_afull_s	: std_logic;
	signal fifo_pfull_s 	: std_logic;
	signal fifo_empty_s	: std_logic;
	signal fifo_aempty_s 	: std_logic;
	signal rx_data_s 	: std_logic_vector(127 downto 0);

	signal crc_rst_s 	: std_logic;
	signal crc_en_s		: std_logic;
	signal crc_chk_s 	: std_logic;
	signal crc_fail_s 	: std_logic;
	signal crc_din_s 	: std_logic_vector(31 downto 0);
	signal crc_result_s 	: std_logic_vector(31 downto 0);

	signal crc_err_cnt_s 	: std_logic_vector(7 downto 0);

	signal data_cnt0_s	: std_logic_vector(15 downto 0);	
	signal data_cnt1_s	: std_logic_vector(15 downto 0);	
	signal data_cnt2_s	: std_logic_vector(15 downto 0);	
	signal data_cnt3_s	: std_logic_vector(15 downto 0);	
	signal data_cnt4_s	: std_logic_vector(15 downto 0);	
	signal data_cnt5_s	: std_logic_vector(15 downto 0);	
	signal data_cnt6_s	: std_logic_vector(15 downto 0);	
	signal data_cnt7_s	: std_logic_vector(15 downto 0);	
	signal dly_cnt_s	: std_logic_vector(15 downto 0);	
	signal buf_cnt_s	: std_logic_vector(15 downto 0);	

begin

	rx_fifo_block : afifo_1kx128
	port map
	(
		WR_CLK		=> MAIN_CLK,
		RD_CLK		=> FM_RXFIFO_CLK,
		RST		=> RESET,
		WR_EN		=> fifo_we_s,
		RD_EN		=> FM_RXFIFO_OE,
		DIN		=> rx_data_s,

		DOUT		=> FM_RXFIFO_DATA,
		ALMOST_FULL	=> fifo_afull_s,
		PROG_FULL	=> fifo_pfull_s,
		FULL		=> fifo_full_s,
		ALMOST_EMPTY	=> fifo_aempty_s,
		EMPTY		=> fifo_empty_s
	);

	FM_RXFIFO_FULL		<= fifo_full_s;
	FM_RXFIFO_AFULL		<= fifo_afull_s;
	FM_RXFIFO_EMPTY		<= fifo_empty_s;
	FM_RXFIFO_AEMPTY	<= fifo_aempty_s;

	crc32_block : crc32_proc
	port map
	(
		RESET		=> crc_rst_s,
		MAIN_CLK	=> MAIN_CLK,
		CRC_EN		=> crc_en_s,
		CRC_CHK		=> crc_chk_s,
		DATA_IN		=> crc_din_s,
		
		CRC_FAIL	=> crc_fail_s,
		CRC_RESULT	=> crc_result_s
         );

---------------------------------------------------------------------------
-- Packet Receive Function
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			crc_rst_s	<= '1';
			crc_en_s	<= '0';
			crc_chk_s	<= '0';
			fifo_we_s	<= '0';
			crc_din_s	<= (others => '0');
			rx_data_s	<= (others => '0');
			
			data_cnt0_s	<= x"0000";
			data_cnt1_s	<= x"1000";
			data_cnt2_s	<= x"2000";
			data_cnt3_s	<= x"3000";
			data_cnt4_s	<= x"4000";
			data_cnt5_s	<= x"5000";
			data_cnt6_s	<= x"6000";
			data_cnt7_s	<= x"7000";
			dly_cnt_s	<= (others => '0');
			buf_cnt_s	<= (others => '0');
			state_s		<= S0;
		elsif MAIN_CLK'event and MAIN_CLK = '1' then
			case state_s is
			when S0   =>
			                crc_rst_s	<= '0';
					crc_en_s	<= '0';
					crc_chk_s	<= '0';
					fifo_we_s	<= '0';
					
					if PDW_TEST_EN = '1' then
						if PDW_TEST_COUNT = x"0000" then
							state_s		<= S10;
						else
							if buf_cnt_s >= PDW_TEST_COUNT then
								state_s		<= S0;
							else
								state_s		<= S10;
							end if;
						end if;
					else
						state_s		<= S1;
					end if;
			when S1   =>
					if M_AXI_RX_TVALID = '1' then
						if M_AXI_RX_TDATA = x"5AA5A55A" then			-- Check if Header = "5AA5A55A"
							crc_en_s	<= '1';
							crc_din_s	<= M_AXI_RX_TDATA;
							state_s		<= S2;
						end if;	
					end if;						
			when S2   =>
					if M_AXI_RX_TVALID = '1' then
						crc_en_s			<= '1';
						crc_din_s			<= M_AXI_RX_TDATA;
						rx_data_s(127 downto 96)	<= M_AXI_RX_TDATA;
						state_s				<= S3;
					else
						crc_en_s  <= '0';
					end if;
			when S3   =>
					if M_AXI_RX_TVALID = '1' then
						crc_en_s		<= '1';
						crc_din_s		<= M_AXI_RX_TDATA;
						rx_data_s(95 downto 64)	<= M_AXI_RX_TDATA;
						state_s			<= S4;
					else
						crc_en_s  <= '0';
					end if;
			when S4   =>
					if M_AXI_RX_TVALID = '1' then
						crc_en_s		<= '1';
						crc_din_s		<= M_AXI_RX_TDATA;
						rx_data_s(63 downto 32)	<= M_AXI_RX_TDATA;
						state_s			<= S5;
					else
						crc_en_s  <= '0';
					end if;
			when S5   =>
					if M_AXI_RX_TVALID = '1' then
						crc_en_s		<= '1';
						crc_din_s		<= M_AXI_RX_TDATA;
						rx_data_s(31 downto 0)	<= M_AXI_RX_TDATA;
						state_s			<= S6;
					else
						crc_en_s  <= '0';
					end if;
			when S6   =>
					if M_AXI_RX_TVALID = '1' then
						crc_en_s		<= '1';
						crc_din_s		<= M_AXI_RX_TDATA;
						state_s			<= S7;
					else
						crc_en_s  <= '0';
					end if;
			when S7   =>
					crc_en_s	<= '0';
					crc_chk_s	<= '1';
					state_s		<= S8;
			when S8   =>
					crc_chk_s	<= '0';
					state_s		<= S9;
			when S9   =>
					if crc_fail_s = '0' then
						fifo_we_s 	<= '1';
					end if;

					crc_rst_s	<= '1';
					crc_din_s	<= (others => '0');
					state_s		<= S0;

-- Test Pattern
			when S10 =>
					if fifo_afull_s = '0' then
						state_s		<= S11;
						rx_data_s	<= data_cnt7_s & data_cnt6_s & data_cnt5_s & data_cnt4_s &
								   data_cnt3_s & data_cnt2_s & data_cnt1_s & data_cnt0_s;
					else
						state_s		<= S10;
					end if;
			when S11 =>
					fifo_we_s	<= '1';
					state_s		<= S12;
			when S12 =>
					fifo_we_s	<= '0';
					state_s		<= S13;
			when S13 =>
					if data_cnt0_s 	>= x"0200" then
						data_cnt0_s	<= x"0000";
						data_cnt1_s	<= x"1000";
						data_cnt2_s	<= x"2000";
						data_cnt3_s	<= x"3000";
						data_cnt4_s	<= x"4000";
						data_cnt5_s	<= x"5000";
						data_cnt6_s	<= x"6000";
						data_cnt7_s	<= x"7000";
						buf_cnt_s	<= buf_cnt_s + 1;
					else
						data_cnt0_s	<= data_cnt0_s + 1;
						data_cnt1_s	<= data_cnt1_s + 1;
						data_cnt2_s	<= data_cnt2_s + 1;
						data_cnt3_s	<= data_cnt3_s + 1;
						data_cnt4_s	<= data_cnt4_s + 1;
						data_cnt5_s	<= data_cnt5_s + 1;
						data_cnt6_s	<= data_cnt6_s + 1;
						data_cnt7_s	<= data_cnt7_s + 1;
					end if;
					state_s  	<= S14;
			when S14 =>
					if dly_cnt_s 	>= PDW_TEST_PERIOD then		-- 1uS
						dly_cnt_s	<= (others => '0');
						state_s  	<= S0;
					else
						dly_cnt_s	<= dly_cnt_s + 1;
					end if;
			when others  => null; 
			end case;
		end if;
	end process;

---------------------------------------------------------------------------
-- CRC Error Check for Reset
---------------------------------------------------------------------------
	process(RESET,crc_fail_s)
	begin
		if RESET = '1' then
			crc_err_cnt_s	<= (others => '0');
		elsif crc_fail_s'event and crc_fail_s = '1' then
			crc_err_cnt_s	<= crc_err_cnt_s + '1';
		end if;
	end process;

	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			CRC_ERR_CNT	<= (others => '0');
		elsif MAIN_CLK'event and MAIN_CLK = '1' then
        		CRC_ERR_CNT	<= crc_err_cnt_s;
		end if;
	end process;

end frame_rx_proc;
