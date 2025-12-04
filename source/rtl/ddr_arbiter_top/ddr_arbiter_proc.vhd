--------------------------------------------------------------------------
-- File        : ddr_arbiter_proc.vhd                              
-- Discription : DDR Arbiter Code
-- Version     : 2025/03/10 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.06.10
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

entity ddr_arbiter_proc is 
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
end ddr_arbiter_proc;

architecture ddr_arbiter_proc of ddr_arbiter_proc is

	type state_type is 
	(
		S0,S1,S2,S3,S4,S5,S6,
		S10,S11,S12,S13,S14,
		S20,S21,S22,S23,S24,S25,S26,S27,
		S30
	);
	signal state_s    : state_type;

	signal rdpdw_addr_s		: std_logic_vector(31 downto 0);
	signal test_data_s		: std_logic_vector(127 downto 0);
--	signal ddr_read_s		: std_logic;
	signal ddr_rd_state_s		: std_logic;
	signal ddr_wr_state_s		: std_logic;
	signal intrfifo_oe_s		: std_logic;
	signal align2ddr_fifo_oe_s	: std_logic;
	signal intr_status_s		: std_logic_vector(3 downto 0);
	signal intr_ch_no_s		: std_logic_vector(8 downto 0);
	signal intr_buf_no_s		: std_logic_vector(8 downto 0);
	signal intr_pdw_cnt_s		: std_logic_vector(9 downto 0);
	
--	component ila_0
--	port
--	(
--	   clk : in std_logic;
--	   probe0 : in std_logic_vector(0 to 0);
--	   probe1 : in std_logic_vector(0 to 0);
--	   probe2 : in std_logic_vector(0 to 0);
--	   probe3 : in std_logic_vector(0 to 0);
--	   probe4 : in std_logic_vector(0 to 0);
--	   probe5 : in std_logic_vector(127 downto 0);
--	   probe6 : in std_logic_vector(31 downto 0)
--	   );
--	 end component;
--	
--	   signal probe0 : std_logic_vector(0 to 0);
--	   signal probe1 : std_logic_vector(0 to 0);
--	   signal probe2 : std_logic_vector(0 to 0);
--	   signal probe3 : std_logic_vector(0 to 0);
--	   signal probe4 : std_logic_vector(0 to 0);
--	   signal probe5 : std_logic_vector(127 downto 0);
--	   signal probe6 : std_logic_vector(31 downto 0);

begin

 --   	probe0(0)	<= ddr_read_s;
--	probe1(0) 	<= ALIGN2DDR_FIFO_EMPTY;
--	probe2(0)	<= DDR_CTRL_RDY;
--	probe3(0) 	<= ddr_wr_state_s;
--	probe4(0)	<= align2ddr_fifo_oe_s;
--	probe5	<= ALIGN2DDR_FIFO_DATA(127 downto 0);
--	probe6	<= ALIGN2DDR_FIFO_DATA(155 downto 128) & x"0";			-- 128bit = 16byte씩 증가
--    
-- 
--    ila_ddr : ila_0
--    port map
--    (
--    clk => DDR_USER_CLK,
--    probe0 => probe0,
--    probe1 => probe1,
--    probe2 => probe2,
--    probe3 => probe3,
--    probe4 => probe4,
--    probe5 => probe5,
--    probe6 => probe6
--    );

--	process(APP_RESET,DDR_RD_START,ddr_read_clr_s)
--	begin
--		if (APP_RESET = '1') or (ddr_read_clr_s = '1') then
--			ddr_read_s	<= '0';
--		elsif DDR_RD_START'event and DDR_RD_START = '0' then	-- DDR Read Done
--			ddr_read_s 	<= '1';
--		end if;
--	end process;

--	process(APP_RESET,DDR_USER_CLK)
--	begin
--		if (APP_RESET = '1') then
--			ddr_read_s	<= '0';
--		elsif DDR_USER_CLK'event and DDR_USER_CLK = '1' then	-- DDR Read Done
--			ddr_read_s 	<= DDR_RD_START;
--		end if;
--	end process;

	INTR_FIFO_OE		<= intrfifo_oe_s;
	INTR_STATUS		<= intr_status_s;
	INTR_CH_NO		<= intr_ch_no_s;
	INTR_BUF_NO		<= intr_buf_no_s;
	INTR_PDW_CNT		<= intr_pdw_cnt_s;

	ALIGN2DDR_FIFO_OE	<= align2ddr_fifo_oe_s;
-------------------------------------------------------------------------
-- DDR3 Controller State Machine
-------------------------------------------------------------------------
	process(APP_RESET,DDR_USER_CLK)
	begin
		if (APP_RESET = '1') then
			ddr_wr_state_s		<= '0';
			ddr_rd_state_s		<= '0';
			CTRL_PDW_ADDR		<= (others => '0');
			CTRL_PDW_DATA		<= (others => '0');
			align2ddr_fifo_oe_s	<= '0';
			intrfifo_oe_s		<= '0';
			BIT_TEST_EN		<= '0';
			intr_status_s		<= (others => '0');
			intr_ch_no_s		<= (others => '0');
			intr_buf_no_s		<= (others => '0');
			intr_pdw_cnt_s		<= (others => '0');
			rdpdw_addr_s		<= (others => '0');
			state_s  		<= S30;
		elsif DDR_USER_CLK'event and DDR_USER_CLK = '1' then
			case state_s is
-------------------------------------------------------------------------
			when S0  =>
			--		if ddr_read_s = '0' then		-- Read가 아닐때 Interrupt Status Update
						if INTR_FIFO_EMPTY = '0' then
							state_s		<= S10;
						else
							state_s		<= S1;
						end if;
			--		else
			--			state_s		<= S1;
			--		end if;
			when S1  =>
					if ALIGN2DDR_FIFO_EMPTY = '0' then
						state_s    		<= S2;
						align2ddr_fifo_oe_s	<= '1';
					else
				--		state_s    		<= S0;
						state_s    		<= S1;
					end if;
-- Write Cycle
			when S2  =>
					state_s      		<= S3;
					align2ddr_fifo_oe_s	<= '0';
			when S3  =>
					state_s		<= S4;
					CTRL_PDW_DATA	<= ALIGN2DDR_FIFO_DATA(127 downto 0);
					CTRL_PDW_ADDR	<= ALIGN2DDR_FIFO_DATA(155 downto 128) & x"0";			-- 128bit = 16byte씩 증가
			when S4  =>
					if DDR_CTRL_RDY = '1' then
						state_s     	<= S5;
					else
						state_s     	<= S4;
					end if;
			when S5  =>
					ddr_wr_state_s	<= '1';
					state_s		<= S6;
			when S6  =>
					state_s		<= S0;
					ddr_wr_state_s	<= '0';

-- Read Cycle
			when S10  =>
					intrfifo_oe_s	<= '1';
					state_s		<= S11;
			when S11  =>
					intrfifo_oe_s	<= '0';
					state_s  	<= S12;
			when S12  =>
					intr_status_s	<= INTR_FIFO_DATA(31 downto 28);
					intr_ch_no_s	<= INTR_FIFO_DATA(27 downto 19);	-- 512Ch
					intr_buf_no_s	<= INTR_FIFO_DATA(18 downto 10);	-- 512Buf
					intr_pdw_cnt_s	<= INTR_FIFO_DATA(9 downto 0);		-- 1024 PDW
					state_s		<= S13;
			when S13  =>
			--		if ddr_read_s = '1' then		-- DDR을 읽기 시작하는지 확인
		--				intr_status_s	<= (others => '0');
						state_s		<= S14;
			--		else
			--			state_s		<= S13;
			--		end if;
			when S14 =>
					intr_status_s	<= (others => '0');
					state_s		<= S0;
-------------------------------------------------------------------------
-- BIT Test State
			when S20 =>
					if DDR_CTRL_RDY = '1' then
						state_s	<= S21;
					else
						state_s	<= S20;
					end if;
			when S21 =>
					state_s 	<= S22;
					CTRL_PDW_ADDR	<= (others => '0');
					CTRL_PDW_DATA	<= BIT_REG_DATA & BIT_REG_DATA & BIT_REG_DATA & BIT_REG_DATA;
			when S22  =>
					ddr_wr_state_s	<= '1';
					state_s     	<= S23;
			when S23  =>
					ddr_wr_state_s	<= '0';
					state_s		<= S24;
			when S24 =>
					if DDR_CTRL_RDY = '1' then
						state_s	<= S25;
					else
						state_s	<= S24;
					end if;
			when S25 =>
					BIT_TEST_EN	<= '1';
					ddr_rd_state_s	<= '1';
					state_s 	<= S26;
			when S26 =>
					ddr_rd_state_s	<= '0';
					state_s 	<= S27;
			when S27 =>
					state_s 	<= S0;
					BIT_TEST_EN	<= '0';
-------------------------------------------------------------------------
-- DDR Test State
			when S30 =>
					if DDR_TEST_EN = '1' then
						state_s 	<= S30;
					else
						state_s 	<= S20;
					end if;
			when others => null;
			end case;
		end if;
	end process;

	DDR_RD_STATE	<= ddr_rd_state_s;
	DDR_WR_STATE	<= ddr_wr_state_s;

end ddr_arbiter_proc;
