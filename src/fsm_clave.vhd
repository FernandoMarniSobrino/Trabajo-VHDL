----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.12.2026 17:40:28
-- Design Name: 
-- Module Name: fsm_clave - Behavioral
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

entity fsm_clave is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           valid : in STD_LOGIC;
           code : in STD_LOGIC_VECTOR (1 downto 0);
           timer_done : in STD_LOGIC;
           timer_start : out STD_LOGIC;
           timer_duration : out STD_LOGIC_VECTOR (15 downto 0);
           led_ok : out STD_LOGIC;
           led_err : out STD_LOGIC;
           state_dbg : out STD_LOGIC_VECTOR (2 downto 0));
end fsm_clave;

architecture Behavioral of fsm_clave is

begin


end Behavioral;
