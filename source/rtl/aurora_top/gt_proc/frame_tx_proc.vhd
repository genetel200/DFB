--------------------------------------------------------------------------
-- File        : frame_tx_proc.vhd                              
-- Discription : Aurora Frame Tx Processor Code
-- Version     : 2025/07/10 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.07.10
--         Discript    : GTX Transmit Process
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

entity frame_tx_proc is
	port
	(
		RESET			: in std_logic;		-- Reset Input
		MAIN_CLK		: in std_logic;		-- GT User Clock Input

		FM_TXFIFO_CLK		: in	std_logic;
		FM_TXFIFO_WE		: in	std_logic;
		FM_TXFIFO_DATA		: in	std_logic_vector(127 downto 0);

		FM_TXFIFO_FULL		: out	std_logic;
		FM_TXFIFO_AFULL		: out	std_logic;
		FM_TXFIFO_AEMPTY	: out	std_logic;
		FM_TXFIFO_EMPTY		: out	std_logic;

		S_AXI_TX_TREADY		: in	std_logic;
		S_AXI_TX_TVALID		: out	std_logic;
		S_AXI_TX_TDATA		: out	std_logic_vector(31 downto 0)
	);
end frame_tx_proc;

architecture frame_tx_proc of frame_tx_proc is
	
	type state_type is 
	(
		S0,S1,S2,S3,S4,S5,S6,S7,S8,
		S10
	);
	signal state_s	: state_type;

	component afifo_16x128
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
		ALMOST_EMPTY	: out 	std_logic;
		FULL		: out 	std_logic;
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

	signal fifo_oe_s	: std_logic;
	signal fifo_full_s 	: std_logic;
	signal fifo_afull_s	: std_logic;
	signal fifo_empty_s	: std_logic;
	signal fifo_aempty_s 	: std_logic;
	signal fifo_dout_s 	: std_logic_vector(127 downto 0);
	signal crc_rst_s 	: std_logic;
	signal crc_last_s 	: std_logic;
	signal crc_en_s		: std_logic;
	signal crc_chk_s 	: std_logic;
	signal crc_fail_s 	: std_logic;
	signal crc_result_s 	: std_logic_vector(31 downto 0);

	signal tx_tvalid_s 	: std_logic;
	signal tx_tready_s 	: std_logic;
	signal tx_data_s 	: std_logic_vector(31 downto 0);
	signal long_cnt_s 	: std_logic_vector(3 downto 0);

begin

	tx_fifo_block : afifo_16x128
	port map
	(
		WR_CLK		=> FM_TXFIFO_CLK,
		RD_CLK		=> MAIN_CLK,
		RST		=> RESET,
		WR_EN		=> FM_TXFIFO_WE,
		RD_EN		=> fifo_oe_s,
		DIN		=> FM_TXFIFO_DATA,

		DOUT		=> fifo_dout_s,
		ALMOST_FULL	=> fifo_afull_s,
		ALMOST_EMPTY	=> fifo_aempty_s,
		FULL		=> fifo_full_s,
		EMPTY		=> fifo_empty_s
	);

	FM_TXFIFO_FULL		<= fifo_full_s;
	FM_TXFIFO_AFULL		<= fifo_afull_s;
	FM_TXFIFO_EMPTY		<= fifo_empty_s;
	FM_TXFIFO_AEMPTY	<= fifo_aempty_s;

	crc32_block : crc32_proc
	port map
	(
		RESET		=> crc_rst_s,
		MAIN_CLK	=> MAIN_CLK,
		CRC_EN		=> crc_en_s,
		CRC_CHK		=> crc_chk_s,
		DATA_IN		=> tx_data_s,
		
		CRC_FAIL	=> crc_fail_s,
		CRC_RESULT	=> crc_result_s
         );

	crc_en_s	<= (tx_tvalid_s and tx_tready_s) and not crc_last_s;

---------------------------------------------------------------------------
-- Packet Transmit Function
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			tx_tvalid_s	<= '0';
			tx_data_s	<= (others => '0');
			fifo_oe_s	<= '0';
			crc_rst_s	<= '1';
			crc_last_s	<= '0';
			crc_chk_s	<= '0';
			long_cnt_s	<= (others => '0');
			state_s		<= S0;
		elsif MAIN_CLK'event and MAIN_CLK = '1' then
			case state_s is
			when S0   =>
					if fifo_empty_s = '0' then
						state_s		<= S1;
						fifo_oe_s	<= '1';
					end if;

					crc_rst_s	<= '0';
					crc_last_s	<= '0';
					tx_tvalid_s	<= '0';
					tx_data_s	<= (others => '0');
			when S1   =>
					if tx_tready_s = '1' then 
						tx_tvalid_s 	<= '1';
						tx_data_s	<= x"5AA5A55A";	-- Header
						long_cnt_s 	<= long_cnt_s + '1';
						state_s		<= S2;
					else
						state_s		<= S10;
					end if;

					fifo_oe_s	<= '0';
			when S2   =>
					if tx_tready_s = '1' then 
						tx_tvalid_s 	<= '1';
						tx_data_s	<= fifo_dout_s(127 downto 96);
						long_cnt_s 	<= long_cnt_s + '1';
						state_s		<= S3;
					else
						state_s		<= S10;
					end if;
			when S3   =>
					if tx_tready_s = '1' then 
						tx_tvalid_s 	<= '1';
						tx_data_s	<= fifo_dout_s(95 downto 64);
						long_cnt_s 	<= long_cnt_s + '1';
						state_s		<= S4;
					else
						state_s		<= S10;
					end if;
			when S4   =>
					if tx_tready_s = '1' then 
						tx_tvalid_s 	<= '1';
						tx_data_s	<= fifo_dout_s(63 downto 32);
						long_cnt_s 	<= long_cnt_s + '1';
						state_s		<= S5;
					else
						state_s		<= S10;
					end if;
			when S5   =>
					if tx_tready_s = '1' then 
						tx_tvalid_s 	<= '1';
						tx_data_s	<= fifo_dout_s(31 downto 0);
						long_cnt_s 	<= long_cnt_s + '1';
						state_s		<= S6;
					else
						state_s		<= S10;
					end if;
			when S6   =>
					if tx_tready_s = '1' then 	-- CRC result value Transmit
				 	        tx_tvalid_s	<= '1';				
						tx_data_s	<= crc_result_s;
				 	        crc_last_s	<= '1';				
						long_cnt_s 	<= long_cnt_s + '1';
						state_s		<= S7;
					else
						state_s		<= S10;
				        end if;
			when S7   =>
					if tx_tready_s = '1' then 
				 	        tx_tvalid_s	<= '1';				
						tx_data_s	<= (others => '0');
						crc_rst_s	<= '1';
						long_cnt_s 	<= long_cnt_s + '1';
						state_s		<= S8;
					else
						state_s		<= S10;
				        end if;
			when S8   =>
					if tx_tready_s = '1' then 
				 	        tx_tvalid_s	<= '1';				
						tx_data_s	<= (others => '1');
						long_cnt_s 	<= (others => '0');
						state_s		<= S0;
					else
						state_s		<= S10;
				        end if;
			when S10  =>
					if tx_tready_s = '1' then 
						tx_tvalid_s	<= '0';				
						if long_cnt_s = x"0" then
							state_s	<= S1;
						elsif long_cnt_s = x"1" then
							state_s	<= S2;
						elsif long_cnt_s = x"2" then
							state_s	<= S3;
						elsif long_cnt_s = x"3" then
							state_s	<= S4;
						elsif long_cnt_s = x"4" then
							state_s	<= S5;
						elsif long_cnt_s = x"5" then
							state_s	<= S6;
						elsif long_cnt_s = x"6" then
							state_s	<= S7;
						elsif long_cnt_s = x"7" then
							state_s	<= S8;
						end if;
					end if;
			when others  => null;
			end case;
		end if;
	end process;

	tx_tready_s	<= S_AXI_TX_TREADY;
	S_AXI_TX_TVALID	<= tx_tvalid_s;
	S_AXI_TX_TDATA	<= tx_data_s;
 
end frame_tx_proc;
