----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.12.2026 17:40:28
-- Design Name: 
-- Module Name: codificador_botones - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity codificador_botones is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           pulse_cb : in STD_LOGIC;
           valid : out STD_LOGIC;
           multi : out STD_LOGIC;
           code : in STD_LOGIC_VECTOR (1 downto 0));
end codificador_botones;

architecture Behavioral of codificador_botones is

begin


end Behavioral;
