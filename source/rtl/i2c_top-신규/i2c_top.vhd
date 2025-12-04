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
end i2c_top;

architecture i2c_top of i2c_top is

	component i2c_proc
	port
	(
		MAIN_CLK	: in	std_logic;
		RESET		: in	std_logic;

		SDA_IN		: in	std_logic;
		SCL_IN		: in	std_logic;
		SDA_OUT		: out	std_logic;

		DEV_ID		: in	std_logic_vector(7 downto 0);
		L_ADDR		: out	std_logic_vector(7 downto 0);
		L_DATA_O	: out	std_logic_vector(7 downto 0);
		L_DATA_I	: in	std_logic_vector(7 downto 0);
		L_WE		: out	std_logic;
		L_OE		: out	std_logic;
		L_OE_READY	: out	std_logic
	);
	end component;

	type mem_type is array (0 to 7) of std_logic_vector(7 downto 0);
	signal i2c_reg_s	: mem_type := (others => (others => '0'));
	
	signal devid_s		: std_logic_vector(7 downto 0);
	signal sda_out_s	: std_logic;
	signal lwe_s		: std_logic;
	signal loe_s		: std_logic;
	signal loe_rdy_s	: std_logic;
	signal laddr_s		: std_logic_vector(7 downto 0);
	signal ldata_o_s	: std_logic_vector(7 downto 0);
	signal ldata_i_s	: std_logic_vector(7 downto 0);

	signal bit_reg_s	: std_logic;
	signal bit_ddr_s	: std_logic;
	signal bit_id_s		: std_logic;

begin

	i2c_slave_block : i2c_proc
	port map
	(
		MAIN_CLK	=> MAIN_CLK,
		RESET		=> RESET,

		SDA_IN		=> I2C_SDA,
		SCL_IN		=> I2C_SCL,
		SDA_OUT		=> sda_out_s,

		DEV_ID		=> devid_s,
		L_ADDR		=> laddr_s,
		L_DATA_O	=> ldata_o_s,
		L_DATA_I	=> ldata_i_s,
		L_WE		=> lwe_s,
		L_OE		=> loe_s,
		L_OE_READY	=> loe_rdy_s
	);

	devid_s <= '0' & DEVICE_ID(7 downto 1);

---------------------------------------------------------
--I2C Register
---------------------------------------------------------		
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			i2c_reg_s(0)	<= x"00";
			i2c_reg_s(1)	<= x"00";
			i2c_reg_s(2)	<= x"45";
			i2c_reg_s(3)	<= x"67";
			i2c_reg_s(4)	<= x"89";
			i2c_reg_s(5)	<= x"AB";
			i2c_reg_s(6)	<= x"CD";
			i2c_reg_s(7)	<= x"EF";
		elsif MAIN_CLK'event and MAIN_CLK = '0' then
			if lwe_s = '1' then
				i2c_reg_s(conv_integer(laddr_s(2 downto 0))) <= ldata_o_s;
			else
				i2c_reg_s(0)	<= x"0" & '0' & bit_id_s & bit_ddr_s & bit_reg_s;
				i2c_reg_s(1)	<= x"0" & "000" & bit_id_s;
			end if;
		end if;
	end process;

	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			ldata_i_s <= (others => '0');
		elsif MAIN_CLK'event and MAIN_CLK = '0' then
			if loe_s = '1' then
				ldata_i_s <= i2c_reg_s(conv_integer(laddr_s(2 downto 0)));
			end if;
		end if;
	end process;

	I2C_SDA <= '0' when sda_out_s = '0' else 'Z';
	
--------------------------------------------------------------------------
-- BIT Test
--------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			bit_reg_s <= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if BIT_REG_DATA /= DEVICE_ID then
				bit_reg_s <= '1';
			else
				bit_reg_s <= '0';
			end if;
		end if;
	end process;
	
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			bit_ddr_s <= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if BIT_DDR_DATA /= DEVICE_ID then
				bit_ddr_s <= '1';
			else
				bit_ddr_s <= '0';
			end if;
		end if;
	end process;
	
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			 bit_id_s <= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if GA(3 downto 0) /= BD_ID then
				bit_id_s <= '1';
			else
				bit_id_s <= '0';
			end if;
		end if;
	end process;
	
end i2c_top;
