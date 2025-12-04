--------------------------------------------------------------------------
-- File        : i2c_proc.vhd                              
-- Discription : I2C Slave Control Code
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

entity i2c_proc is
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
end i2c_proc;

architecture i2c_proc of i2c_proc is

	signal rx_reg_s		: std_logic_vector (7 downto 0);
	signal tx_reg_s		: std_logic_vector (7 downto 0);
	signal start_s		: std_logic;
	signal stop_s		: std_logic;
	signal clr_start_s	: std_logic;
	signal clr_stop_s	: std_logic;
	signal cnt_s		: integer range 0 to 31;
	signal oe_s		: std_logic;
	signal read_s		: std_logic;
	signal select_s		: std_logic;

	signal scl_d_s		: std_logic_vector(23 downto 0);
	signal sda_d_s		: std_logic_vector(23 downto 0);
	signal scl_s		: std_logic;
	signal sda_in_s		: std_logic;

begin

	process(MAIN_CLK)
	begin
		if MAIN_CLK'event and MAIN_CLK = '1' then
			scl_d_s	<= scl_d_s(22 downto 0) & I2C_SCL;
		end if;
	end process;

	process(MAIN_CLK)
	begin
		if MAIN_CLK'event and MAIN_CLK = '0' then
			if scl_d_s = x"FFFFFF" then
				scl_s	<= '1';
			elsif scl_d_s = x"000000" then
				scl_s	<= '0';
			end if;
		end if;
	end process;

	process(MAIN_CLK)
	begin
		if MAIN_CLK'event and MAIN_CLK = '1' then
			sda_d_s	<= sda_d_s(22 downto 0) & I2C_SDA;
		end if;
	end process;

	process(MAIN_CLK)
	begin
		if MAIN_CLK'event and MAIN_CLK = '0' then
			if sda_d_s = x"FFFFFF" then
				sda_in_s	<= '1';
			elsif sda_d_s = x"000000" then
				sda_in_s	<= '0';
			end if;
		end if;
	end process;


	process(RESET,sda_in_s,clr_start_s)
	begin
		if RESET = '1' or clr_start_s = '1' then
			start_s	<= '0';
		elsif sda_in_s'event and sda_in_s = '0' then
			if scl_s = '1' then
				start_s	<= '1';
			end if;
		end if;
	end process;

	process(RESET,sda_in_s,clr_stop_s)
	begin
		if RESET = '1' or clr_stop_s = '1' then
			stop_s	<= '0';
		elsif sda_in_s'event and sda_in_s = '1' then
			if scl_s = '1' then
				stop_s	<= '1';
			end if;
		end if;
	end process;

	process(RESET,scl_s)
	begin
		if RESET = '1' then
			cnt_s	<= 0;
		elsif scl_s'event and scl_s = '0' then
			if start_s = '1' then
				cnt_s	<= 0;
			elsif cnt_s < 17 then
				cnt_s	<= cnt_s + 1;
			end if;
		end if;
	end process;

	process(RESET,scl_s,CLR_VALID)
	begin
		if RESET = '1' or CLR_VALID = '1' then
			RX_DATA_VALID	<= '0';
			clr_start_s	<= '0';
		elsif scl_s'event and scl_s = '1' then
			if cnt_s = 0 then
				clr_start_s	<= '1';
				ADDRESS		<= (others => '0');
				rx_reg_s	<= rx_reg_s(6 downto 0) & sda_in_s;
			elsif cnt_s = 7 then
				clr_start_s	<= '0';
				ADDRESS		<= rx_reg_s(6 downto 0) & sda_in_s;
			elsif cnt_s = 16 then
				if select_s = '1' then
					if ADDRESS(0) = '0' then
						RX_DATA		<= rx_reg_s(6 downto 0) & sda_in_s;
						RX_DATA_VALID	<= '1';
					end if;
				end if;
			else
				rx_reg_s	<= rx_reg_s(6 downto 0) & sda_in_s;
			end if;
		end if;
	end process;

	select_s	<= '1' when (ADDRESS(7 downto 4) = DEVICE_ID(7 downto 4)) and 
			            (ADDRESS(3 downto 1) /= b"010") else '0';
	read_s		<= ADDRESS(0);

	process(RESET,scl_s)
	begin
		if RESET = '1' then
			oe_s	<= '0';
		elsif scl_s'event and scl_s = '0' then
			if select_s = '1' then
				if cnt_s = 7 then
					tx_reg_s	<= x"00";
					oe_s		<= '1';
				elsif cnt_s = 8 then
					tx_reg_s	<= TX_DATA;
					if read_s = '1' then
						oe_s	<= '1';
					else
						oe_s	<= '0';
					end if;
				elsif cnt_s = 16 then
					tx_reg_s	<= x"00";
					if read_s = '0' then
						oe_s	<= '1';
					else
						oe_s	<= '0';
					end if;
				elsif cnt_s = 17 then
						oe_s	<= '0';
				else
					tx_reg_s	<= tx_reg_s(6 downto 0) & '0';
				end if;
			else
				oe_s	<= '0';
			end if;
			
		end if;
	end process;

	I2C_SDA	<= tx_reg_s(7) when oe_s = '1' else 'Z';

end i2c_proc;
