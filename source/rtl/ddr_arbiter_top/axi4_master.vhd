--------------------------------------------------------------------------
-- File        : axi4_mastart.vhd                              
-- Discription : AXI4 Master Code
-- Version     : 2025/07/10 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2025.07.10
--	   - Initial 
--
--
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

entity axi4_master is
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
end axi4_master;
	
architecture axi4_master of axi4_master is
	
	type state_type is
	(
		IDLE,WRITE_ADDR,WRITE_DATA,WRITE_RESP,
	       	READ_ADDR,READ_DATA,BUS_DONE
	);
	
	signal state_s		: state_type := IDLE;
	
	signal awvalid_s	: std_logic := '0';
	signal wvalid_s		: std_logic := '0';
	signal bready_s		: std_logic := '0';
	signal arvalid_s	: std_logic := '0';
	signal rready_s		: std_logic := '0';
	signal wlast_s		: std_logic := '0';
	
	signal address_s	: std_logic_vector(31 downto 0)	:= (others => '0');
	signal write_data_s	: std_logic_vector(127 downto 0) := (others => '0');
	signal read_data_s	: std_logic_vector(127 downto 0) := (others => '0');
	signal bus_err_s	: std_logic := '0';

	signal read_clr_s	: std_logic;
	signal write_clr_s	: std_logic;
	signal read_s		: std_logic;
	signal write_s		: std_logic;
	signal bit_testen_s	: std_logic;
	signal bit_testen_clr_s	: std_logic;
	
begin

	process(RESET,READ_STATE,read_clr_s)
	begin
		if  (RESET = '1') or (read_clr_s = '1') then
			read_s	<= '0';
		elsif  READ_STATE'event and READ_STATE = '1' then
			read_s	<= '1';
		end if;
	end process;

	process(RESET,WRITE_STATE,write_clr_s)
	begin
		if  (RESET = '1') or (write_clr_s = '1') then
			write_s	<= '0';
		elsif  WRITE_STATE'event and WRITE_STATE = '1' then
			write_s	<= '1';
		end if;
	end process;

	process(RESET,BIT_TEST_EN,bit_testen_clr_s)
	begin
		if RESET = '1' or bit_testen_clr_s = '1' then
			bit_testen_s	<= '0';
		elsif BIT_TEST_EN'event and BIT_TEST_EN = '1' then
			bit_testen_s	<= '1';
		end if;
	end process;

---------------------------------------------------------------------------
-- AXI4 FSM (128-bit AXI Master)
---------------------------------------------------------------------------
	process(RESET,ACLK)
	begin
		if RESET = '1' then
			state_s			<= IDLE;
			address_s		<= (others => '0');
			write_data_s		<= (others => '0');
			read_data_s		<= (others => '0');
			awvalid_s		<= '0';
			wvalid_s		<= '0';
			bready_s		<= '0';
			arvalid_s		<= '0';
			rready_s		<= '0';
			wlast_s			<= '0';
			bus_err_s		<= '0';
			write_clr_s		<= '0';
			read_clr_s		<= '0';
			CTRL_RDY		<= '1';
			bit_testen_clr_s	<= '0';
			BIT_DDR_DATA		<= (others => '0');
		elsif ACLK'event and ACLK = '1' then
			case state_s is
			when IDLE => 
				if write_s = '1' then
					bus_err_s	<= '0';
					address_s	<= DDR_ADDR;
					write_data_s	<= DDR_WR_DATA;
					awvalid_s	<= '1';
 					state_s		<= WRITE_ADDR;
					CTRL_RDY	<= '0';
				elsif read_s = '1' then
					address_s	<= DDR_ADDR;
					arvalid_s	<= '1';
					state_s 	<= READ_ADDR;
					CTRL_RDY 	<= '0';
				else
					state_s 	<= IDLE;
					CTRL_RDY 	<= '1';
				end if;
			when WRITE_ADDR => 
				if M_AXI_AWREADY = '1' and awvalid_s = '1' then
					awvalid_s	<= '0';
					wvalid_s	<= '1';
					wlast_s		<= '1';		-- single transfer => WLAST=1
					state_s		<= WRITE_DATA;
				end if;
			when WRITE_DATA => 
				if M_AXI_WREADY = '1' and wvalid_s = '1' then
					wvalid_s	<= '0';
					bready_s	<= '1';
					state_s		<= WRITE_RESP;
				end if;
			when WRITE_RESP => 
				if M_AXI_BVALID = '1' and bready_s = '1' then
					bready_s	<= '0';
					if M_AXI_BRESP /= "00" then	-- OKAY가 아니면 에러
						bus_err_s	<= '1';
					end if;
					write_clr_s	<= '1';
					state_s		<= BUS_DONE;
				end if;
			when READ_ADDR => 
				if M_AXI_ARREADY = '1' and arvalid_s ='1' then
					arvalid_s	<= '0';
					rready_s	<= '1';
					state_s		<= READ_DATA;
				end if;
			when READ_DATA => 
				if M_AXI_RVALID = '1' and rready_s = '1'then
					rready_s	<= '0';

					if M_AXI_RRESP /= "00" then
						bus_err_s	<= '1';
					else
						read_data_s	<= M_AXI_RDATA;
						if bit_testen_s = '1' then
							bit_testen_clr_s	<= '1';
							BIT_DDR_DATA		<= M_AXI_RDATA(31 downto 0);
						end if;
					end if;
					read_clr_s	<= '1';
					state_s		<= BUS_DONE;
				end if;
			when BUS_DONE => 
				--완료상태유지,신호모두비활성화
				awvalid_s		<= '0';
				wvalid_s		<= '0';
				bready_s		<= '0';
				arvalid_s		<= '0';
				rready_s		<= '0';
				write_clr_s		<= '0';
				read_clr_s		<= '0';
				bit_testen_clr_s	<= '0';
				state_s			<= IDLE;
			when others => state_s	<= IDLE;
			end case;
		end if;
	end process;
	
			
--Assign outputs
	M_AXI_AWID	<= (others => '0');	--fixed ID0
	M_AXI_AWADDR	<= address_s;
	M_AXI_AWLEN	<= (others => '0');	--burst length = 1(single)
	M_AXI_AWSIZE	<= "100";		--128bit = 16bytes = 2^4(encoded as 4)
	M_AXI_AWBURST	<= "01";		--INCR BURST(single transfer here)
	M_AXI_AWVALID	<= awvalid_s;
	
	M_AXI_WDATA	<= write_data_s;
	M_AXI_WSTRB	<= (others => '1');
	M_AXI_WLAST	<= wlast_s;
	M_AXI_WVALID	<= wvalid_s;
	
	M_AXI_BREADY	<= bready_s;
	
	M_AXI_ARID	<= (others => '0');	--fixed ID0
	M_AXI_ARADDR	<= address_s;
	M_AXI_ARLEN	<= (others => '0');	--burst length = 1
	M_AXI_ARSIZE	<= "100";		--128bit
	M_AXI_ARBURST	<= "01";		--INCR BURST
	M_AXI_ARVALID	<= arvalid_s;
	M_AXI_RREADY	<= rready_s;
	
	DDR_RD_DATA	<= read_data_s;
	AXI_ERROR	<= bus_err_s;
	
end axi4_master;
