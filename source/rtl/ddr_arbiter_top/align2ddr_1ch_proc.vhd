--------------------------------------------------------------------------
-- File      : align2ddr_proc.vhd                              
-- Discription : Data to DDR memory Align Code
-- Version   : 2025/07/10 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.07.10
--	   - Initial 
--
--
---------------------------------------------------------------------------
-- Designed by : Hyeong-Beom Ju(hbjoo@ceres-tech.co.kr)
-- Company   : Ceres Technology Inc.
---------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use IEEE.std_logic_unsigned.all;

entity align2ddr_1ch_proc is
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
end align2ddr_1ch_proc;

architecture align2ddr_1ch_proc of align2ddr_1ch_proc is
 
	component sfifo_4kx156
	port
	(
		CLK		: in  std_logic;
		RST		: in  std_logic;
		WR_EN		: in  std_logic;
		RD_EN		: in  std_logic;
		DIN		: in  std_logic_vector(155 downto 0);

		DOUT		: out std_logic_vector(155 downto 0);
		ALMOST_FULL	: out std_logic;
		ALMOST_EMPTY	: out std_logic;
		FULL		: out std_logic;
		EMPTY		: out std_logic
	);
	end component;

	component sfifo_1kx32
	port
	(
		CLK		: in  std_logic;
		RST		: in  std_logic;
		WR_EN		: in  std_logic;
		RD_EN		: in  std_logic;
		DIN		: in  std_logic_vector(31 downto 0);

		DOUT		: out std_logic_vector(31 downto 0);
		ALMOST_FULL	: out std_logic;
		ALMOST_EMPTY	: out std_logic;
		FULL		: out std_logic;
		EMPTY		: out std_logic
	);
	end component;

	component timer_blk
	port (
		RESET		: in	std_logic;
		CLK_1MS		: in	std_logic;
		TIMER_START	: in	std_logic;
		TIMER_RESET	: in	std_logic;
		TIMER_VALUE	: in	std_logic_vector(31 downto 0);
		TIME_INT_CLR	: in	std_logic;

		TIME_INT	: out	std_logic
		);
	end component;

	type state_type is
	(
		S0,S1,S2,S3,S4,S5,S6,S7
	);
	signal state_s			: state_type;

	signal fifo_we_s		: std_logic;
	signal fifo_full_s		: std_logic;
	signal fifo_afull_s		: std_logic;
	signal fifo_empty_s		: std_logic;
	signal fifo_aempty_s		: std_logic;
	signal intrfifo_we_s		: std_logic;
	signal intrfifo_full_s		: std_logic;
	signal intrfifo_afull_s		: std_logic;
	signal intrfifo_empty_s		: std_logic;
	signal intrfifo_aempty_s	: std_logic;
	signal timer_start_s		: std_logic;
	signal timer_rst_s		: std_logic;
	signal time_int_s		: std_logic;
	signal time_int_clr_s		: std_logic;
	signal intrfifo_din_s		: std_logic_vector(31 downto 0);
	signal fifo_din_s		: std_logic_vector(155 downto 0);
	signal fifo_dout_s		: std_logic_vector(155 downto 0);
	signal ddr_addr_s		: std_logic_vector(9 downto 0);
	signal ddr_buf_s		: std_logic_vector(8 downto 0);

	signal pdw_no_val_s		: std_logic_vector(9 downto 0);		--현존이전것 1024로 적용함, 현존것은 512
	signal timer_val_s		: std_logic_vector(31 downto 0);

--    	signal probe0	: std_logic_vector(0 to 0);
--	signal probe1 	: std_logic_vector(0 to 0);
--	signal probe2 	: std_logic_vector(127 downto 0);
--	signal probe3 	: std_logic_vector(27 downto 0);
--	signal probe4	: std_logic_vector(0 to 0);
--	signal probe5 	: std_logic_vector(0 to 0);
--	signal probe6	: std_logic_vector(0 to 0);
--	signal probe7 	: std_logic_vector(0 to 0);
--	signal probe8 	: std_logic_vector(31 downto 0);
--	signal probe9 	: std_logic_vector(0 to 0);
--	signal probe10	: std_logic_vector(0 to 0);
--	signal probe11 	: std_logic_vector(0 to 0);
--	signal probe12 	: std_logic_vector(0 to 0);
--    
--	
--	component ila_2
--	port
--	(
--	   clk : in std_logic;
--	   probe0 : in std_logic_vector(0 to 0);
--	   probe1 : in std_logic_vector(0 to 0);
--	   probe2 : in std_logic_vector(127 downto 0);
--	   probe3 : in std_logic_vector(27 downto 0);
--	   probe4 : in std_logic_vector(0 to 0);
--	   probe5 : in std_logic_vector(0 to 0);
--	   probe6 : in std_logic_vector(0 to 0);
--	   probe7 : in std_logic_vector(0 to 0);
--	   probe8 : in std_logic_vector(31 downto 0);
--	   probe9 : in std_logic_vector(0 to 0);
--	   probe10 : in std_logic_vector(0 to 0);
--	   probe11 : in std_logic_vector(0 to 0);
--	   probe12 : in std_logic_vector(0 to 0)
--	   );
--	 end component;
--	
--	
begin

--    	probe0(0)	<= fifo_we_s;
--	probe1(0) 	<= ALIGN2DDR_FIFO_OE;
--	probe2 		<= fifo_din_s(127 downto 0);
--	probe3 		<= fifo_din_s(155 downto 128);
--	probe4(0) 	<= fifo_empty_s;
--	probe5(0)	<= fifo_full_s;
--    	probe6(0)	<= intrfifo_we_s;
--    	probe7(0)	<= INTR_FIFO_OE;
--	probe8 		<= intrfifo_din_s;
--	probe9(0) 	<= intrfifo_empty_s;
--	probe10(0)	<= intrfifo_full_s;
--	probe11(0) 	<= timer_start_s;
--	probe12(0)	<= time_int_s;
--    
-- 
--    ila_align : ila_2
--    port map
--    (
--    clk => DDR_USER_CLK,
--    probe0 => probe0,
--    probe1 => probe1,
--    probe2 => probe2,
--    probe3 => probe3,
--    probe4 => probe4,
--    probe5 => probe5,
--    probe6 => probe6, 
--    probe7 => probe7, 
--    probe8 => probe8,
--    probe9 => probe9, 
--    probe10 => probe10,
--    probe11 => probe11, 
--    probe12 => probe12 
--    );

	ALIGN_FIFO_CLK	<= DDR_USER_CLK;

	align2ddr_fifo_block : sfifo_4kx156
	port map
	(
		CLK		=> DDR_USER_CLK,
		RST		=> RESET,
		WR_EN		=> fifo_we_s,
		RD_EN		=> ALIGN2DDR_FIFO_OE,
		DIN		=> fifo_din_s,

		DOUT		=> fifo_dout_s,
		ALMOST_FULL	=> fifo_afull_s,
		ALMOST_EMPTY	=> fifo_aempty_s,
		FULL		=> fifo_full_s,
		EMPTY		=> fifo_empty_s
	);

	ALIGN2DDR_FIFO_FULL 	<= fifo_full_s;
	ALIGN2DDR_FIFO_AFULL 	<= fifo_afull_s;
	ALIGN2DDR_FIFO_EMPTY 	<= fifo_empty_s;
	ALIGN2DDR_FIFO_AEMPTY	<= fifo_aempty_s;
	ALIGN2DDR_FIFO_DATA	<= fifo_dout_s;

	intrrupt_fifo_block : sfifo_1kx32
	port map
	(
		CLK		=> DDR_USER_CLK,
		RST		=> RESET,
		WR_EN		=> intrfifo_we_s,
		RD_EN		=> INTR_FIFO_OE,
		DIN		=> intrfifo_din_s,

		DOUT		=> INTR_FIFO_DATA,
		ALMOST_FULL	=> intrfifo_afull_s,
		ALMOST_EMPTY	=> intrfifo_aempty_s,
		FULL		=> intrfifo_full_s,
		EMPTY		=> intrfifo_empty_s
	);

	INTR_FIFO_AFULL		<= intrfifo_afull_s;
	INTR_FIFO_AEMPTY	<= intrfifo_aempty_s;
	INTR_FIFO_FULL		<= intrfifo_full_s;
	INTR_FIFO_EMPTY		<= intrfifo_empty_s;

	timer_block : timer_blk
	port map
	(
		RESET		=> RESET, 
		CLK_1MS		=> CLK_1MS, 
		TIMER_START	=> timer_start_s, 
		TIMER_RESET	=> timer_rst_s, 
		TIMER_VALUE	=> timer_val_s, 
		TIME_INT_CLR	=> time_int_clr_s, 

		TIME_INT	=> time_int_s 
	);

	process(RESET,DDR_USER_CLK)
	begin
		if (RESET = '1') then
			pdw_no_val_s	<= (others => '0');
			timer_val_s	<= (others => '0');
		elsif DDR_USER_CLK'event and DDR_USER_CLK = '1' then
			pdw_no_val_s	<= PDW_NO_VALUE(9 downto 0);
			timer_val_s	<= TIMER_VALUE(31 downto 0);
		end if;
	end process;

---------------------------------------------------------------------------
-- Fliter FIFO to Align FIFO
---------------------------------------------------------------------------
	process(RESET,DDR_USER_CLK)
	begin
		if RESET = '1' then
			state_s		<= S0;
			fifo_we_s	<= '0';
			fifo_din_s 	<= (others => '0');
			intrfifo_we_s	<= '0';
			intrfifo_din_s 	<= (others => '0');
			timer_start_s	<= '0';
			timer_rst_s	<= '0';
			time_int_clr_s	<= '0';
			ddr_addr_s 	<= (others => '0');
			ddr_buf_s	<= (others => '0');
			ALIGN_FIFO_OE	<= '0';
		elsif DDR_USER_CLK'event and DDR_USER_CLK = '1' then
			case state_s is
			when S0  =>
				if (time_int_s = '1') then
					ddr_addr_s			<= (others => '0');
					ddr_buf_s 			<= ddr_buf_s + '1';
					intrfifo_din_s(31 downto 28) 	<= "0010";
					intrfifo_din_s(27 downto 19)	<= '0' & x"00" ;	-- 512
					intrfifo_din_s(18 downto 0)	<= ddr_buf_s & ddr_addr_s;	
					intrfifo_we_s			<= '1';
					state_s				<= S5;
				else
					if ALIGN_FIFO_EMPTY = '0' then 
						if fifo_afull_s = '0' then
							state_s 	<= S1;
						else
							state_s 	<= S0;
						end if;
					else
						state_s 	<= S0;
					end if;
				end if;
			when S1  =>
				ALIGN_FIFO_OE	<= '1';
				timer_start_s	<= '1';
				state_s	<= S2;
			when S2  =>
			       	ALIGN_FIFO_OE	<= '0';
				state_s	<= S3;
			when S3  =>
				fifo_din_s(127 downto 0) 	<= ALIGN_FIFO_DATA;
				fifo_din_s(137 downto 128) 	<= ddr_addr_s(9 downto 0);
				fifo_din_s(146 downto 138) 	<= ddr_buf_s;
				fifo_din_s(155 downto 147) 	<= '0' & x"00";
				fifo_we_s	<= '1';
				timer_start_s 	<= '0';
				state_s		<= S4;
			when S4  =>
				if ddr_addr_s < (pdw_no_val_s - '1')then
					ddr_addr_s			<= ddr_addr_s + '1';
				else
					ddr_addr_s			<= (others => '0');
					ddr_buf_s			<= ddr_buf_s + '1';
					intrfifo_din_s(31 downto 28)	<= "0001";
					intrfifo_din_s(27 downto 19) 	<= '0' & x"00";
					intrfifo_din_s(18 downto 0)	<= ddr_buf_s & (ddr_addr_s + '1');
 					intrfifo_we_s			<= '1'; 
					timer_rst_s			<= '1';
				end if;
				fifo_we_s 	<= '0';
				state_s 	<= S6;
			when S5  =>
				state_s		<= S6;
 				intrfifo_we_s	<= '0'; 
				time_int_clr_s	<= '1';
				timer_rst_s	<= '1';
			when S6	 =>
				state_s		<= S7;
				time_int_clr_s	<= '0';
				timer_rst_s	<= '0';
 				intrfifo_we_s	<= '0'; 
			when S7  =>
				state_s		<= S0;
			when others => null;
			end case;
		end if;
	end process;

end align2ddr_1ch_proc;
