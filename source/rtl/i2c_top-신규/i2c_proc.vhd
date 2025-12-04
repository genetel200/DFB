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
use IEEE.numeric_std.all;

entity i2c_proc is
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
		L_OE_READY	: out   std_logic
	);
end i2c_proc;

architecture i2c_proc of i2c_proc is

	type state1_type is
 	(
		S_IDLE, S_START, S_SHIFTIN, S_RW, S_SENDACK, S_SENDACK2, S_SENDNACK,
		S_ADDR, S_WRITE, S_SHIFTOUT, S_READ, S_WAITACK
	);
	type state2_type is
	(
		OP_READ, OP_L_WRITE
	);
	
	signal state_s		: state1_type;
	signal next_state_s	: state1_type;
	signal op_state_s	: state2_type;

	signal scl_fedge_s 	: std_logic;
	signal scl_redge_s 	: std_logic;
	signal bus_start_s 	: std_logic;
	signal bus_stop_s  	: std_logic;
	signal sda_q0_s 	: std_logic;
	signal sda_q1_s 	: std_logic;
	signal sda_q2_s 	: std_logic;
	signal scl_q0_s 	: std_logic;
	signal scl_q1_s 	: std_logic;
	signal scl_q2_s 	: std_logic;
	signal sda_s		: std_logic;
	signal addr_inc_s 	: std_logic;
	signal oe_s 		: std_logic;
	signal read_rdy_s 	: std_logic;
	signal addr_s 		: std_logic_vector(7 downto 0);
	signal next_addr_s 	: std_logic_vector(7 downto 0);
	signal shift_s 		: std_logic_vector(7 downto 0);
	signal cnt_s 		: integer range 0 to 7;
begin

	process(RESET,MAIN_CLK)
	begin
		if (RESET = '1') then
			scl_q0_s <= '1';
			scl_q1_s <= '1';
			scl_q2_s <= '1';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			scl_q0_s <= SCL_IN;
			scl_q1_s <= scl_q0_s;
			scl_q2_s <= scl_q1_s;
		end if;
	end process;

	process(RESET,MAIN_CLK)
	begin
		if (RESET = '1') then
			sda_q0_s <= '1';
			sda_q1_s <= '1';
			sda_q2_s <= '1';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			sda_q0_s <= SDA_IN;
			sda_q1_s <= sda_q0_s;
			sda_q2_s <= sda_q1_s;
		end if;
	end process;

	scl_redge_s <= scl_q1_s and not scl_q2_s;
	scl_fedge_s <= not scl_q1_s and scl_q2_s;
	
-- START Detect Process
	process(RESET,MAIN_CLK)
	begin
		if (RESET = '1') then
			bus_start_s <= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if (sda_q2_s = '1' and sda_q1_s = '0' and scl_q1_s = '1') then
				bus_start_s <= '1';
			else	
				bus_start_s <= '0';
			end if;
		end if;
	end process;
	
-- STOP Detect Process
	process(RESET,MAIN_CLK)
	begin
		if (RESET = '1') then
			bus_stop_s <= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if (sda_q2_s = '0' and sda_q1_s = '1' and scl_q1_s = '1') then
				bus_stop_s <= '1';
			else	
				bus_stop_s <= '0';
			end if;
		end if;
	end process;
	
	sda_s <= sda_q1_s;
	
	process(RESET,MAIN_CLK)
	begin
		if (RESET = '1') then
			L_OE <= '0';
		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			L_OE <= oe_s;
		end if;
	end process;

-- Main State Machine Process
	process(MAIN_CLK, RESET)
	begin
		if (RESET = '1') then
			state_s		<= S_IDLE;
			SDA_OUT 	<= '1';
			L_WE		<= '0';
			oe_s		<= '0';
			addr_s		<= (others => '0');
			L_DATA_O	<= (others => '0');
			shift_s		<= (others => '0');
			read_rdy_s	<= '0';

		elsif (MAIN_CLK'event and MAIN_CLK = '1') then
			if (bus_stop_s = '1') then
				state_s		<= S_IDLE;
				SDA_OUT		<= '1';
				op_state_s	<= OP_READ;
				L_WE		<= '0';
				oe_s		<= '0';
				addr_inc_s	<= '0';
			elsif (bus_start_s = '1') then
				state_s		<= S_START;
				SDA_OUT		<= '1';
				op_state_s	<= OP_READ;
				L_WE		<= '0';
				oe_s		<= '0';
				addr_inc_s	<= '0';
			elsif (state_s = S_IDLE) then
				state_s		<= S_IDLE;
				SDA_OUT		<= '1';
				op_state_s	<= OP_READ;
				L_WE		<= '0';
				oe_s		<= '0';
				addr_inc_s	<= '0';
			elsif (state_s = S_START) then
				shift_s		<= (others => '0');
				state_s		<= S_SHIFTIN;
				next_state_s	<= S_RW;
				cnt_s		<= 6;
			elsif (state_s = S_SHIFTIN) then
				if (scl_redge_s = '1') then
					shift_s(7 downto 1)	<= shift_s(6 downto 0);
					shift_s(0)		<= sda_s;
					if (cnt_s = 0) then
						state_s		<= next_state_s;
						cnt_s		<= 7;
					else
						cnt_s		<= cnt_s - 1;
					end if;
				end if;
			elsif (state_s = S_RW) then
				if (scl_redge_s = '1') then
					if (shift_s = DEV_ID) then
						state_s	<= S_SENDACK;
						if (sda_s = '1') then
							op_state_s	<= OP_READ;
							oe_s	<= '1';
						else
							op_state_s	<= OP_L_WRITE;
							next_state_s	<= S_ADDR;
							addr_inc_s	<= '0';
						end if;
					else
						state_s	<= S_SENDNACK;
					end if;
				end if;
			elsif (state_s = S_SENDACK) then
				L_WE	<= '0';
				oe_s	<= '0';
				if (scl_fedge_s = '1') then
					SDA_OUT	<= '0';
					cnt_s	<= 7;
					if (op_state_s= OP_L_WRITE) then
						state_s		<= S_SENDACK2;
					else -- OP_READ
						state_s		<= S_SHIFTOUT;
						shift_s		<= L_DATA_I;
                        			read_rdy_s	<= '1';
					end if;
				end if;
			elsif (state_s = S_SENDACK2) then
				if (scl_fedge_s = '1') then
					SDA_OUT	<= '1';
					state_s	<= S_SHIFTIN;
					shift_s	<= (others => '0');
					if (addr_inc_s = '1') then
						addr_s	<= next_addr_s;
					end if;
				end if;
			elsif (state_s = S_SENDNACK) then
				if (scl_fedge_s = '1') then
					SDA_OUT	<= '1';
					state_s	<= S_IDLE;
				end if;
			elsif (state_s = S_ADDR) then
				addr_s	<= shift_s;
				next_state_s	<= S_WRITE;
				state_s	<= S_SENDACK;
				addr_inc_s	<= '0';
			elsif (state_s = S_WRITE) then
				L_DATA_O	<= shift_s;
				next_state_s	<= S_WRITE;
				state_s		<= S_SENDACK;
				L_WE		<= '1';
				addr_inc_s	<= '1';
			elsif (state_s = S_SHIFTOUT) then
				read_rdy_s	<= '0';
				if (scl_fedge_s = '1') then
					SDA_OUT	<= shift_s(7);
					shift_s(7 downto 1)	<= shift_s(6 downto 0);
					shift_s(0)		<= '1';
					if (cnt_s = 0) then
						state_s	<= S_READ;
						addr_s	<= next_addr_s;
						oe_s	<= '1';
					else
						cnt_s	<= cnt_s - 1;
					end if;
				end if;
			elsif (state_s = S_READ) then
				oe_s	<= '0';
				if (scl_fedge_s = '1') then
					SDA_OUT	<= '1';
					state_s	<= S_WAITACK;
				end if;
			elsif (state_s = S_WAITACK) then
				if (scl_redge_s = '1') then
					if (sda_s = '0') then
						state_s		<= S_SHIFTOUT;
						cnt_s		<= 7;
						shift_s		<= L_DATA_I;
						read_rdy_s	<= '1';
					else
						state_s	<= S_IDLE;
					end if;
				end if;
			end if;
		end if;
	end process;
					
	L_OE_READY	<= read_rdy_s;
	L_ADDR		<= addr_s;
	next_addr_s	<= (others => '0') when (addr_s = x"FF") else
			    std_logic_vector(to_unsigned(to_integer(unsigned( addr_s )) + 1, 8));

end i2c_proc;

