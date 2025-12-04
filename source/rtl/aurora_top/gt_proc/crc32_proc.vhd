-------------------------------------------------------------------------
-- File        : crc32_proc.vhd                              
-- Discript    : CRC32 Processor Code
-- Version     : 2024/06/20 - Rev. 1.0
--
-- Code Revision History : 
--
--	1. V1.0	- 2024.06.20
--         CRC-32 is defined as:
--         Width       : 32
--         Polynomial  : x^32+x^26+x^23+x^22+x^16+x^12+x^11+
--                       x^10+x^8+x^7+x^5+x^4+x^2+x^1+1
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

entity crc32_proc is
	port
	(
		RESET      : in std_logic;			-- Reset Input
		MAIN_CLK   : in std_logic;			-- Main Clock Input
		CRC_EN     : in std_logic;			-- CRC Enable Input
		CRC_CHK    : in std_logic;			-- CRC Check Enable Input
		DATA_IN    : in std_logic_vector(31 downto 0);	-- CRC Data Input
	
		CRC_FAIL   : out std_logic;			-- CRC Result Fail Output
		CRC_RESULT : out std_logic_vector(31 downto 0)	-- CRC Result Vlaue Input
	);
end crc32_proc;
	
architecture crc32_proc of crc32_proc is
	
	signal crc_val_s: std_logic_vector(31 downto 0);
	
begin

---------------------------------------------------------------------------
-- CRC32 Main Processor
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			crc_val_s <= (others => '0');
		elsif MAIN_CLK'event and MAIN_CLK = '0' then
			if CRC_EN = '1' then
				crc_val_s(0) <= DATA_IN(31) xor DATA_IN(30) xor DATA_IN(29) xor 
						DATA_IN(28) xor DATA_IN(26) xor DATA_IN(25) xor 
						DATA_IN(24) xor DATA_IN(16) xor DATA_IN(12) xor
						DATA_IN(10) xor DATA_IN(9) xor DATA_IN(6) xor 
						DATA_IN(0) xor crc_val_s(0) xor 
						crc_val_s(6) xor crc_val_s(9) xor
						crc_val_s(10) xor crc_val_s(12) xor 
						crc_val_s(16) xor crc_val_s(24) xor
						crc_val_s(25) xor crc_val_s(26) xor
						crc_val_s(28) xor crc_val_s(29) xor 
						crc_val_s(30) xor crc_val_s(31);
						crc_val_s(1) <= DATA_IN(28) xor DATA_IN(27) xor DATA_IN(24) xor
						DATA_IN(17) xor DATA_IN(16) xor DATA_IN(13) xor 
						DATA_IN(12) xor DATA_IN(11) xor DATA_IN(9) xor
						DATA_IN(7) xor DATA_IN(6) xor DATA_IN(1) xor 
						DATA_IN(0) xor crc_val_s(0) xor 
						crc_val_s(1) xor crc_val_s(6) xor
						crc_val_s(7) xor crc_val_s(9) xor 
						crc_val_s(11) xor crc_val_s(12) xor
						crc_val_s(13) xor crc_val_s(16) xor
						crc_val_s(17) xor crc_val_s(24) xor 
						crc_val_s(27) xor crc_val_s(28);
						crc_val_s(2) <= DATA_IN(31) xor DATA_IN(30) xor DATA_IN(26) xor
						DATA_IN(24) xor DATA_IN(18) xor DATA_IN(17) xor 
						DATA_IN(16) xor DATA_IN(14) xor DATA_IN(13) xor
						DATA_IN(9) xor DATA_IN(8) xor DATA_IN(7) xor 
						DATA_IN(6) xor DATA_IN(2) xor DATA_IN(1) xor
						DATA_IN(0) xor crc_val_s(0) xor
						crc_val_s(1) xor crc_val_s(2) xor
						crc_val_s(6) xor crc_val_s(7) xor
						crc_val_s(8) xor crc_val_s(9) xor
						crc_val_s(13) xor crc_val_s(14) xor
						crc_val_s(16) xor crc_val_s(17) xor 
						crc_val_s(18) xor crc_val_s(24) xor
						crc_val_s(26) xor crc_val_s(30) xor
						crc_val_s(31);
				crc_val_s(3) <= DATA_IN(31) xor DATA_IN(27) xor DATA_IN(25) xor
						DATA_IN(19) xor DATA_IN(18) xor DATA_IN(17) xor 
						DATA_IN(15) xor DATA_IN(14) xor DATA_IN(10) xor
						DATA_IN(9) xor DATA_IN(8) xor DATA_IN(7) xor 
						DATA_IN(3) xor DATA_IN(2) xor DATA_IN(1) xor
						crc_val_s(1) xor crc_val_s(2) xor
						crc_val_s(3) xor crc_val_s(7) xor
						crc_val_s(8) xor crc_val_s(9) xor
						crc_val_s(10) xor crc_val_s(14) xor
						crc_val_s(15) xor crc_val_s(17) xor
						crc_val_s(18) xor crc_val_s(19) xor
						crc_val_s(25) xor crc_val_s(27) xor
						crc_val_s(31);
				crc_val_s(4) <= DATA_IN(31) xor DATA_IN(30) xor DATA_IN(29) xor
						DATA_IN(25) xor DATA_IN(24) xor DATA_IN(20) xor 
						DATA_IN(19) xor DATA_IN(18) xor DATA_IN(15) xor
						DATA_IN(12) xor DATA_IN(11) xor DATA_IN(8) xor 
						DATA_IN(6) xor DATA_IN(4) xor DATA_IN(3) xor
						DATA_IN(2) xor DATA_IN(0) xor crc_val_s(0) xor 
						crc_val_s(2) xor crc_val_s(3) xor
						crc_val_s(4) xor crc_val_s(6) xor 
						crc_val_s(8) xor crc_val_s(11) xor 
						crc_val_s(12) xor crc_val_s(15) xor
						crc_val_s(18) xor crc_val_s(19) xor 
						crc_val_s(20) xor crc_val_s(24) xor 
						crc_val_s(25) xor crc_val_s(29) xor
						crc_val_s(30) xor crc_val_s(31);
				crc_val_s(5) <= DATA_IN(29) xor DATA_IN(28) xor DATA_IN(24) xor
						DATA_IN(21) xor DATA_IN(20) xor DATA_IN(19) xor 
						DATA_IN(13) xor DATA_IN(10) xor DATA_IN(7) xor
						DATA_IN(6) xor DATA_IN(5) xor DATA_IN(4) xor 
						DATA_IN(3) xor DATA_IN(1) xor DATA_IN(0) xor
						crc_val_s(0) xor crc_val_s(1) xor
						crc_val_s(3) xor crc_val_s(4) xor
						crc_val_s(5) xor crc_val_s(6) xor
						crc_val_s(7) xor crc_val_s(10) xor
						crc_val_s(13) xor crc_val_s(19) xor
						crc_val_s(20) xor crc_val_s(21) xor
						crc_val_s(24) xor crc_val_s(28) xor
						crc_val_s(29);
				crc_val_s(6) <= DATA_IN(30) xor DATA_IN(29) xor DATA_IN(25) xor
						DATA_IN(22) xor DATA_IN(21) xor DATA_IN(20) xor 
						DATA_IN(14) xor DATA_IN(11) xor DATA_IN(8) xor
						DATA_IN(7) xor DATA_IN(6) xor DATA_IN(5) xor 
						DATA_IN(4) xor DATA_IN(2) xor DATA_IN(1) xor
						crc_val_s(1) xor crc_val_s(2) xor
						crc_val_s(4) xor crc_val_s(5) xor
						crc_val_s(6) xor crc_val_s(7) xor
						crc_val_s(8) xor crc_val_s(11) xor
						crc_val_s(14) xor crc_val_s(20) xor
						crc_val_s(21) xor crc_val_s(22) xor
						crc_val_s(25) xor crc_val_s(29) xor
						crc_val_s(30);
				crc_val_s(7) <= DATA_IN(29) xor DATA_IN(28) xor DATA_IN(25) xor
						DATA_IN(24) xor DATA_IN(23) xor DATA_IN(22) xor 
						DATA_IN(21) xor DATA_IN(16) xor DATA_IN(15) xor
						DATA_IN(10) xor DATA_IN(8) xor DATA_IN(7) xor 
						DATA_IN(5) xor DATA_IN(3) xor DATA_IN(2) xor
						DATA_IN(0) xor crc_val_s(0) xor
						crc_val_s(2) xor crc_val_s(3) xor
						crc_val_s(5) xor crc_val_s(7) xor
						crc_val_s(8) xor crc_val_s(10) xor 
						crc_val_s(15) xor crc_val_s(16) xor
						crc_val_s(21) xor crc_val_s(22) xor
						crc_val_s(23) xor crc_val_s(24) xor
						crc_val_s(25) xor crc_val_s(28) xor
						crc_val_s(29);
				crc_val_s(8) <= DATA_IN(31) xor DATA_IN(28) xor DATA_IN(23) xor
						DATA_IN(22) xor DATA_IN(17) xor DATA_IN(12) xor 
						DATA_IN(11) xor DATA_IN(10) xor DATA_IN(8) xor
						DATA_IN(4) xor DATA_IN(3) xor DATA_IN(1) xor 
						DATA_IN(0) xor crc_val_s(0) xor
						crc_val_s(1) xor crc_val_s(3) xor
						crc_val_s(4) xor crc_val_s(8) xor 
						crc_val_s(10) xor crc_val_s(11) xor
						crc_val_s(12) xor crc_val_s(17) xor
						crc_val_s(22) xor crc_val_s(23) xor 
						crc_val_s(28) xor crc_val_s(31);
						crc_val_s(9) <= DATA_IN(29) xor DATA_IN(24) xor DATA_IN(23) xor
						DATA_IN(18) xor DATA_IN(13) xor DATA_IN(12) xor 
						DATA_IN(11) xor DATA_IN(9) xor DATA_IN(5) xor
						DATA_IN(4) xor DATA_IN(2) xor DATA_IN(1) xor 
						crc_val_s(1) xor crc_val_s(2) xor
						crc_val_s(4) xor crc_val_s(5) xor
						crc_val_s(9) xor crc_val_s(11) xor 
						crc_val_s(12) xor crc_val_s(13) xor
						crc_val_s(18) xor crc_val_s(23) xor
						crc_val_s(24) xor crc_val_s(29);
						crc_val_s(10) <= DATA_IN(31) xor DATA_IN(29) xor DATA_IN(28) xor
						DATA_IN(26) xor DATA_IN(19) xor DATA_IN(16) xor 
						DATA_IN(14) xor DATA_IN(13) xor DATA_IN(9) xor
						DATA_IN(5) xor DATA_IN(3) xor DATA_IN(2) xor 
						DATA_IN(0) xor crc_val_s(0) xor
						crc_val_s(2) xor crc_val_s(3) xor
						crc_val_s(5) xor crc_val_s(9) xor 
						crc_val_s(13) xor crc_val_s(14) xor
						crc_val_s(16) xor crc_val_s(19) xor
						crc_val_s(26) xor crc_val_s(28) xor 
						crc_val_s(29) xor crc_val_s(31);
				crc_val_s(11) <= DATA_IN(31) xor DATA_IN(28) xor DATA_IN(27)
						xor DATA_IN(26) xor DATA_IN(25) xor DATA_IN(24) xor 
						DATA_IN(20) xor DATA_IN(17) xor DATA_IN(16) xor
						DATA_IN(15) xor DATA_IN(14) xor DATA_IN(12) xor 
						DATA_IN(9) xor DATA_IN(4) xor DATA_IN(3) xor
						DATA_IN(1) xor DATA_IN(0) xor crc_val_s(0) xor 
						crc_val_s(1) xor crc_val_s(3) xor
						crc_val_s(4) xor crc_val_s(9) xor
						crc_val_s(12) xor crc_val_s(14) xor 
						crc_val_s(15) xor crc_val_s(16) xor
						crc_val_s(17) xor crc_val_s(20) xor
						crc_val_s(24) xor crc_val_s(25) xor 
						crc_val_s(26) xor crc_val_s(27) xor
						crc_val_s(28) xor crc_val_s(31);
						crc_val_s(12) <= DATA_IN(31) xor DATA_IN(30) xor DATA_IN(27) xor 
						DATA_IN(24) xor DATA_IN(21) xor DATA_IN(18) xor 
						DATA_IN(17) xor DATA_IN(15) xor DATA_IN(13) xor
						DATA_IN(12) xor DATA_IN(9) xor DATA_IN(6) xor 
						DATA_IN(5) xor DATA_IN(4) xor DATA_IN(2) xor 
						DATA_IN(1) xor DATA_IN(0) xor crc_val_s(0) xor 
						crc_val_s(1) xor crc_val_s(2) xor 
						crc_val_s(4) xor crc_val_s(5) xor 
						crc_val_s(6) xor crc_val_s(9) xor 
						crc_val_s(12) xor crc_val_s(13) xor
						crc_val_s(15) xor crc_val_s(17) xor
						crc_val_s(18) xor crc_val_s(21) xor 
						crc_val_s(24) xor crc_val_s(27) xor
						crc_val_s(30) xor crc_val_s(31);
						crc_val_s(13) <= DATA_IN(31) xor DATA_IN(28) xor DATA_IN(25)
						xor DATA_IN(22) xor DATA_IN(19) xor DATA_IN(18) xor 
						DATA_IN(16) xor DATA_IN(14) xor DATA_IN(13)
						xor DATA_IN(10) xor DATA_IN(7) xor DATA_IN(6) xor 
						DATA_IN(5) xor DATA_IN(3) xor DATA_IN(2) xor
						DATA_IN(1) xor crc_val_s(1) xor
						crc_val_s(2) xor crc_val_s(3) xor
						crc_val_s(5) xor crc_val_s(6) xor 
						crc_val_s(7) xor crc_val_s(10) xor
						crc_val_s(13) xor crc_val_s(14) xor
						crc_val_s(16) xor crc_val_s(18) xor 
						crc_val_s(19) xor crc_val_s(22) xor
						crc_val_s(25) xor crc_val_s(28) xor
						crc_val_s(31);
				crc_val_s(14) <= DATA_IN(29) xor DATA_IN(26) xor DATA_IN(23) xor
						DATA_IN(20) xor DATA_IN(19) xor DATA_IN(17) xor 
						DATA_IN(15) xor DATA_IN(14) xor DATA_IN(11) xor
						DATA_IN(8) xor DATA_IN(7) xor DATA_IN(6) xor 
						DATA_IN(4) xor DATA_IN(3) xor DATA_IN(2) xor 
						crc_val_s(2) xor crc_val_s(3) xor
						crc_val_s(4) xor crc_val_s(6) xor
						crc_val_s(7) xor crc_val_s(8) xor
						crc_val_s(11) xor crc_val_s(14) xor
						crc_val_s(15) xor crc_val_s(17) xor
						crc_val_s(19) xor crc_val_s(20) xor
						crc_val_s(23) xor crc_val_s(26) xor
						crc_val_s(29);
				crc_val_s(15) <= DATA_IN(30) xor DATA_IN(27) xor DATA_IN(24) xor
						DATA_IN(21) xor DATA_IN(20) xor DATA_IN(18) xor 
						DATA_IN(16) xor DATA_IN(15) xor DATA_IN(12) xor
						DATA_IN(9) xor DATA_IN(8) xor DATA_IN(7) xor 
						DATA_IN(5) xor DATA_IN(4) xor DATA_IN(3) xor
						crc_val_s(3) xor crc_val_s(4) xor
						crc_val_s(5) xor crc_val_s(7) xor
						crc_val_s(8) xor crc_val_s(9) xor
						crc_val_s(12) xor crc_val_s(15) xor
						crc_val_s(16) xor crc_val_s(18) xor 
						crc_val_s(20) xor crc_val_s(21) xor
						crc_val_s(24) xor crc_val_s(27) xor
						crc_val_s(30);
				crc_val_s(16) <= DATA_IN(30) xor DATA_IN(29) xor DATA_IN(26) xor
						DATA_IN(24) xor DATA_IN(22) xor DATA_IN(21) xor 
						DATA_IN(19) xor DATA_IN(17) xor DATA_IN(13) xor
						DATA_IN(12) xor DATA_IN(8) xor DATA_IN(5) xor 
						DATA_IN(4) xor DATA_IN(0) xor crc_val_s(0) xor
						crc_val_s(4) xor crc_val_s(5) xor
						crc_val_s(8) xor crc_val_s(12) xor
						crc_val_s(13) xor crc_val_s(17) xor
						crc_val_s(19) xor crc_val_s(21) xor
						crc_val_s(22) xor crc_val_s(24) xor
						crc_val_s(26) xor crc_val_s(29) xor
						crc_val_s(30);
				crc_val_s(17) <= DATA_IN(31) xor DATA_IN(30) xor DATA_IN(27) xor
						DATA_IN(25) xor DATA_IN(23) xor DATA_IN(22) xor 
						DATA_IN(20) xor DATA_IN(18) xor DATA_IN(14) xor
						DATA_IN(13) xor DATA_IN(9) xor DATA_IN(6) xor 
						DATA_IN(5) xor DATA_IN(1) xor crc_val_s(1) xor
						crc_val_s(5) xor crc_val_s(6) xor
						crc_val_s(9) xor crc_val_s(13) xor
						crc_val_s(14) xor crc_val_s(18) xor
						crc_val_s(20) xor crc_val_s(22) xor
						crc_val_s(23) xor crc_val_s(25) xor
						crc_val_s(27) xor crc_val_s(30) xor
						crc_val_s(31);
				crc_val_s(18) <= DATA_IN(31) xor DATA_IN(28) xor DATA_IN(26) xor
						DATA_IN(24) xor DATA_IN(23) xor DATA_IN(21) xor 
						DATA_IN(19) xor DATA_IN(15) xor DATA_IN(14) xor
						DATA_IN(10) xor DATA_IN(7) xor DATA_IN(6) xor 
						DATA_IN(2) xor crc_val_s(2) xor
						crc_val_s(6) xor crc_val_s(7) xor
						crc_val_s(10) xor crc_val_s(14) xor 
						crc_val_s(15) xor crc_val_s(19) xor
						crc_val_s(21) xor crc_val_s(23) xor
						crc_val_s(24) xor crc_val_s(26) xor 
						crc_val_s(28) xor crc_val_s(31);
				crc_val_s(19) <= DATA_IN(29) xor DATA_IN(27) xor DATA_IN(25) xor
						DATA_IN(24) xor DATA_IN(22) xor DATA_IN(20) xor 
						DATA_IN(16) xor DATA_IN(15) xor DATA_IN(11) xor
						DATA_IN(8) xor DATA_IN(7) xor DATA_IN(3) xor 
						crc_val_s(3) xor crc_val_s(7) xor
						crc_val_s(8) xor crc_val_s(11) xor
						crc_val_s(15) xor crc_val_s(16) xor 
						crc_val_s(20) xor crc_val_s(22) xor
						crc_val_s(24) xor crc_val_s(25) xor
						crc_val_s(27) xor crc_val_s(29);
				crc_val_s(20) <= DATA_IN(30) xor DATA_IN(28) xor DATA_IN(26) xor
						DATA_IN(25) xor DATA_IN(23) xor DATA_IN(21) xor 
						DATA_IN(17) xor DATA_IN(16) xor DATA_IN(12) xor 
						DATA_IN(9) xor DATA_IN(8) xor DATA_IN(4) xor 
						crc_val_s(4) xor crc_val_s(8) xor
						crc_val_s(9) xor crc_val_s(12) xor
						crc_val_s(16) xor crc_val_s(17) xor 
						crc_val_s(21) xor crc_val_s(23) xor
						crc_val_s(25) xor crc_val_s(26) xor
						crc_val_s(28) xor crc_val_s(30);
				crc_val_s(21) <= DATA_IN(31) xor DATA_IN(29) xor DATA_IN(27) xor 
						DATA_IN(26) xor DATA_IN(24) xor DATA_IN(22) xor 
						DATA_IN(18) xor DATA_IN(17) xor DATA_IN(13) xor
						DATA_IN(10) xor DATA_IN(9) xor DATA_IN(5) xor 
						crc_val_s(5) xor crc_val_s(9) xor
						crc_val_s(10) xor crc_val_s(13) xor
						crc_val_s(17) xor crc_val_s(18) xor 
						crc_val_s(22) xor crc_val_s(24) xor 
						crc_val_s(26) xor crc_val_s(27) xor
						crc_val_s(29) xor crc_val_s(31);
						crc_val_s(22) <= DATA_IN(31) xor DATA_IN(29) xor DATA_IN(27) xor
						DATA_IN(26) xor DATA_IN(24) xor DATA_IN(23) xor 
						DATA_IN(19) xor DATA_IN(18) xor DATA_IN(16) xor
						DATA_IN(14) xor DATA_IN(12) xor DATA_IN(11) xor 
						DATA_IN(9) xor DATA_IN(0) xor crc_val_s(0) xor
						crc_val_s(9) xor crc_val_s(11) xor
						crc_val_s(12) xor crc_val_s(14) xor
						crc_val_s(16) xor crc_val_s(18) xor
						crc_val_s(19) xor crc_val_s(23) xor
						crc_val_s(24) xor crc_val_s(26) xor
						crc_val_s(27) xor crc_val_s(29) xor
						crc_val_s(31);
				crc_val_s(23) <= DATA_IN(31) xor DATA_IN(29) xor DATA_IN(27) xor
						DATA_IN(26) xor DATA_IN(20) xor DATA_IN(19) xor 
						DATA_IN(17) xor DATA_IN(16) xor DATA_IN(15) xor
						DATA_IN(13) xor DATA_IN(9) xor DATA_IN(6) xor 
						DATA_IN(1) xor DATA_IN(0) xor crc_val_s(0) xor
						crc_val_s(1) xor crc_val_s(6) xor
						crc_val_s(9) xor crc_val_s(13) xor
						crc_val_s(15) xor crc_val_s(16) xor
						crc_val_s(17) xor crc_val_s(19) xor
						crc_val_s(20) xor crc_val_s(26) xor
						crc_val_s(27) xor crc_val_s(29) xor
						crc_val_s(31);
				crc_val_s(24) <= DATA_IN(30) xor DATA_IN(28) xor DATA_IN(27) xor
						DATA_IN(21) xor DATA_IN(20) xor DATA_IN(18) xor 
						DATA_IN(17) xor DATA_IN(16) xor DATA_IN(14) xor
						DATA_IN(10) xor DATA_IN(7) xor DATA_IN(2) xor 
						DATA_IN(1) xor crc_val_s(1) xor
						crc_val_s(2) xor crc_val_s(7) xor
						crc_val_s(10) xor crc_val_s(14) xor 
						crc_val_s(16) xor crc_val_s(17) xor
						crc_val_s(18) xor crc_val_s(20) xor
						crc_val_s(21) xor crc_val_s(27) xor 
						crc_val_s(28) xor crc_val_s(30);
				crc_val_s(25) <= DATA_IN(31) xor DATA_IN(29) xor DATA_IN(28) xor
						DATA_IN(22) xor DATA_IN(21) xor DATA_IN(19) xor 
						DATA_IN(18) xor DATA_IN(17) xor DATA_IN(15) xor
						DATA_IN(11) xor DATA_IN(8) xor DATA_IN(3) xor 
						DATA_IN(2) xor crc_val_s(2) xor
						crc_val_s(3) xor crc_val_s(8) xor
						crc_val_s(11) xor crc_val_s(15) xor 
						crc_val_s(17) xor crc_val_s(18) xor
						crc_val_s(19) xor crc_val_s(21) xor
						crc_val_s(22) xor crc_val_s(28) xor 
						crc_val_s(29) xor crc_val_s(31);
				crc_val_s(26) <= DATA_IN(31) xor DATA_IN(28) xor DATA_IN(26) xor
						DATA_IN(25) xor DATA_IN(24) xor DATA_IN(23) xor 
						DATA_IN(22) xor DATA_IN(20) xor DATA_IN(19) xor
						DATA_IN(18) xor DATA_IN(10) xor DATA_IN(6) xor 
						DATA_IN(4) xor DATA_IN(3) xor DATA_IN(0) xor
						crc_val_s(0) xor crc_val_s(3) xor
						crc_val_s(4) xor crc_val_s(6) xor
						crc_val_s(10) xor crc_val_s(18) xor
						crc_val_s(19) xor crc_val_s(20) xor
						crc_val_s(22) xor crc_val_s(23) xor
						crc_val_s(24) xor crc_val_s(25) xor
						crc_val_s(26) xor crc_val_s(28) xor
						crc_val_s(31);
				crc_val_s(27) <= DATA_IN(29) xor DATA_IN(27) xor DATA_IN(26) xor
						DATA_IN(25) xor DATA_IN(24) xor DATA_IN(23) xor 
						DATA_IN(21) xor DATA_IN(20) xor DATA_IN(19) xor
						DATA_IN(11) xor DATA_IN(7) xor DATA_IN(5) xor 
						DATA_IN(4) xor DATA_IN(1) xor crc_val_s(1) xor
						crc_val_s(4) xor crc_val_s(5) xor
						crc_val_s(7) xor crc_val_s(11) xor
						crc_val_s(19) xor crc_val_s(20) xor
						crc_val_s(21) xor crc_val_s(23) xor
						crc_val_s(24) xor crc_val_s(25) xor
						crc_val_s(26) xor crc_val_s(27) xor
						crc_val_s(29);
				crc_val_s(28) <= DATA_IN(30) xor DATA_IN(28) xor DATA_IN(27) xor
						DATA_IN(26) xor DATA_IN(25) xor DATA_IN(24) xor 
						DATA_IN(22) xor DATA_IN(21) xor DATA_IN(20) xor
						DATA_IN(12) xor DATA_IN(8) xor DATA_IN(6) xor 
						DATA_IN(5) xor DATA_IN(2) xor crc_val_s(2) xor
						crc_val_s(5) xor crc_val_s(6) xor
						crc_val_s(8) xor crc_val_s(12) xor
						crc_val_s(20) xor crc_val_s(21) xor
						crc_val_s(22) xor crc_val_s(24) xor
						crc_val_s(25) xor crc_val_s(26) xor
						crc_val_s(27) xor crc_val_s(28) xor
						crc_val_s(30);
				crc_val_s(29) <= DATA_IN(31) xor DATA_IN(29) xor DATA_IN(28) xor
						DATA_IN(27) xor DATA_IN(26) xor DATA_IN(25) xor 
						DATA_IN(23) xor DATA_IN(22) xor DATA_IN(21) xor
						DATA_IN(13) xor DATA_IN(9) xor DATA_IN(7) xor 
						DATA_IN(6) xor DATA_IN(3) xor crc_val_s(3) xor
						crc_val_s(6) xor crc_val_s(7) xor
						crc_val_s(9) xor crc_val_s(13) xor
						crc_val_s(21) xor crc_val_s(22) xor
						crc_val_s(23) xor crc_val_s(25) xor
						crc_val_s(26) xor crc_val_s(27) xor
						crc_val_s(28) xor crc_val_s(29) xor
						crc_val_s(31);
				crc_val_s(30) <= DATA_IN(30) xor DATA_IN(29) xor DATA_IN(28) xor
						DATA_IN(27) xor DATA_IN(26) xor DATA_IN(24) xor 
						DATA_IN(23) xor DATA_IN(22) xor DATA_IN(14) xor
						DATA_IN(10) xor DATA_IN(8) xor DATA_IN(7) xor 
						DATA_IN(4) xor crc_val_s(4) xor
						crc_val_s(7) xor crc_val_s(8) xor
						crc_val_s(10) xor crc_val_s(14) xor 
						crc_val_s(22) xor crc_val_s(23) xor
						crc_val_s(24) xor crc_val_s(26) xor
						crc_val_s(27) xor crc_val_s(28) xor 
						crc_val_s(29) xor crc_val_s(30);
				crc_val_s(31) <= DATA_IN(31) xor DATA_IN(30) xor DATA_IN(29) xor
						DATA_IN(28) xor DATA_IN(27) xor DATA_IN(25) xor 
						DATA_IN(24) xor DATA_IN(23) xor DATA_IN(15) xor
						DATA_IN(11) xor DATA_IN(9) xor DATA_IN(8) xor 
						DATA_IN(5) xor crc_val_s(5) xor
						crc_val_s(8) xor crc_val_s(9) xor
						crc_val_s(11) xor crc_val_s(15) xor 
						crc_val_s(23) xor crc_val_s(24) xor
						crc_val_s(25) xor crc_val_s(27) xor
						crc_val_s(28) xor crc_val_s(29) xor 
						crc_val_s(30) xor crc_val_s(31);
			end if;
		end if;
	end process;
					
	CRC_RESULT <= crc_val_s;
		
---------------------------------------------------------------------------
-- CRC32 Checker
---------------------------------------------------------------------------
	process(RESET,MAIN_CLK)
	begin
		if RESET = '1' then
			CRC_FAIL <= '0';
		elsif MAIN_CLK'event and MAIN_CLK = '1' then 
			if CRC_CHK = '1' then
				if crc_val_s /= x"00000000" then
					CRC_FAIL <= '1';
				else
					CRC_FAIL <= '0';
				end if;
			end if;
		end if;
	end process;
						
end crc32_proc;
