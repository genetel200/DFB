--------------------------------------------------------------------------
-- File        : i2c_top.vhd                              
-- Discription : I2C Top Code
-- Version     : 2025/06/20 - Rev. 1.0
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

entity i2c_top is
	generic
	(
		DEVICE_ID 	: std_logic_vector(31 downto 0) := x"D3643EE0";	-- 하위(7:0)->I2C ADDR : x"B0" = 추적스캔판, x"E0" = 탐지필터판
		BD_ID		: std_logic_vector(3 downto 0)	:= x"9"		-- x"9" = 추적스캔판, x"3" = 탐지필터판
	);
	port
	(
		RESET		: in	std_logic;
		MAIN_CLK	: in	std_logic;	-- 40Mhz
		GA		: in	std_logic_vector(5 downto 0);
		BIT_REG_DATA	: in	std_logic_vector(31 downto 0);
		BIT_DDR_DATA	: in	std_logic_vector(31 downto 0);

		I2C_SCL		: in	std_logic;
		I2C_SDA		: inout	std_logic
	);
end i2c_top;
	
architecture i2c_top of i2c_top is

	component i2c_proc
	port
	(
		RESET		: in	 std_logic;
		MAIN_CLK	: in	 std_logic;
		I2C_SCL		: in	 std_logic;
		CLR_VALID 	: in	 std_logic;
		DEVICE_ID 	: in	 std_logic_vector(7 downto 0);
		TX_DATA 	: in	 std_logic_vector(7 downto 0);
		
		ADDRESS		: buffer std_logic_vector(7 downto 0);
		RX_DATA 	: out	 std_logic_vector(7 downto 0);
		RX_DATA_VALID	: out	 std_logic;
		I2C_SDA		: inout	 std_logic
	);
	end component;

	type mem_type is array(0 to 7) of std_logic_vector(7 downto 0);
	signal wr_reg_s		: mem_type := (others => (others => '0'));
	signal rd_reg_s		: mem_type := (others => (others => '0'));
	
	signal dev_id_s		: std_logic_vector(7 downto 0); 
	
	signal rx_data_valid_s	: std_logic;
	signal clr_valid_s	: std_logic;
	signal rx_data_s	: std_logic_vector(7 downto 0);
	signal tx_data_s	: std_logic_vector(7 downto 0);
	signal addr_s		: std_logic_vector(7 downto 0);
	
	signal bit_reg_s	: std_logic;
	signal bit_ddr_s	: std_logic;
--	signal bit_id_s 	: std_logic;

begin

	i2c_proc_block : i2c_proc 
	port map
	(			 
		RESET		=> RESET,		
		MAIN_CLK	=> MAIN_CLK,
		I2C_SCL		=> I2C_SCL,
		CLR_VALID 	=> clr_valid_s,
		DEVICE_ID 	=> dev_id_s, 		
		TX_DATA 	=> tx_data_s, 		

		ADDRESS		=> addr_s, 		
		RX_DATA 	=> rx_data_s, 		
		RX_DATA_VALID	=> rx_data_valid_s, 
		I2C_SDA		=> I2C_SDA
	);

	dev_id_s	<= DEVICE_ID(7 downto 0);

---------------------------------------------------------------------------
-- I2C Register
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			wr_reg_s(2)	<= x"00";
			wr_reg_s(3)	<= x"00";
			wr_reg_s(4)	<= x"00";
			wr_reg_s(5)	<= x"00";
			wr_reg_s(6)	<= x"00";
			wr_reg_s(7)	<= x"00";
		elsif MAIN_CLK'event and MAIN_CLK = '0' then
			if rx_data_valid_s = '1' then
				wr_reg_s(CONV_INTEGER(addr_s(3 downto 1))) 	<= rx_data_s;
				clr_valid_s 	<= '1';
			else
				clr_valid_s 	<= '0';
			
			-- read i2c registers
				rd_reg_s(0)	<= x"0" & "00" & bit_ddr_s & bit_reg_s;	--0x1 
--				rd_reg_s(1)	<= x"0" & "000" & bit_id_s;	--0x3
				rd_reg_s(1)	<= wr_reg_s(1); --0x3
				rd_reg_s(2)	<= wr_reg_s(2); --0x5
				rd_reg_s(3)	<= wr_reg_s(3); --0x7
				rd_reg_s(4)	<= wr_reg_s(4); --0x9				
				rd_reg_s(5)	<= wr_reg_s(5); --0xb
				rd_reg_s(6)	<= wr_reg_s(6); --0xd
				rd_reg_s(7)	<= wr_reg_s(7); --0xf
			end if;
		end if;
	end process;
	
	tx_data_s 	<= rd_reg_s(conv_integer(addr_s(3 downto 1)));
	
---------------------------------------------------------------------------
-- BIT Test
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			bit_reg_s 	<= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if BIT_REG_DATA /= DEVICE_ID then
				bit_reg_s 	<= '1';
			else
				bit_reg_s 	<= '0';
			end if;
		end if;
	end process;
	
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			bit_ddr_s 	<= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if BIT_DDR_DATA /= DEVICE_ID then
				bit_ddr_s 	<= '1';
			else
				bit_ddr_s 	<= '0';
			end if;
		end if;
	end process;
	
--	process(RESET,MAIN_CLK)
--	begin
--		if RESET = '1' then
--			bit_id_s 	<= '0';
--		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
--			if GA(3 downto 0) /= BD_ID then
--				bit_id_s 	<= '1';
--			else
--				bit_id_s 	<= '0';
--			end if;
--		end if;
--	end process;
	
end i2c_top;
