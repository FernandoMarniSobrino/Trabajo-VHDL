----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.12.2026 18:00:13
-- Design Name: 
-- Module Name: sincronizador_tb - Behavioral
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

entity sincronizador_tb is
--  Port ( );
end sincronizador_tb;

architecture Behavioral of sincronizador_tb is

component sincronizador
port(
clk:in std_logic;
reset:in std_logic;
async_in:in std_logic;
sync_out:out std_logic
);
end component;
signal clk:std_logic:='0';
signal reset:std_logic:='1';
signal async_in:std_logic:='0';
signal sync_out:std_logic;
constant CLK_PERIOD:time:=10ns;

begin
uut:sincronizador
port map(
clk=>clk,
reset=>reset,
async_in=>async_in,
sync_out=>sync_out
);
clk<=not clk after CLK_PERIOD/2;
stim_proc: process
begin
--reset inicial
reset<='1';
wait for 3*CLK_PERIOD;
reset<='0';
wait for 2*CLK_PERIOD;
--entrada asíncrona
wait for CLK_PERIOD/4;
async_in<='1';
--tras 2 flancos de reloj, salida vale 1
wait for 3*CLK_PERIOD;
assert sync_out='1'
report "Error: sync_out deberia ser 0 tras la sincronizacion."
severity error;
--vuelve a 0
async_in<='0';
wait for 3*CLK_PERIOD;
assert sync_out='0'
report "Error: sync-out deberia ser 0 tras la sincronizacion"
severity error;
--pulso asíncrono
wait for CLK_PERIOD/4;
async_in<='1';
wait for CLK_PERIOD/2;
async_in<='0';
wait for CLK_PERIOD/4;

report "Simulación terminada" severity note;
wait;
end process;

end Behavioral;
