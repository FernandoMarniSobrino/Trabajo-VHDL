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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity prescaler_tb is
--  Port ( );
end prescaler_tb;

architecture Behavioral of prescaler_tb is

component prescaler
port (
clk: in  STD_LOGIC;
reset: in  STD_LOGIC;
tick: out STD_LOGIC
);
end component;

signal clk: STD_LOGIC := '0';
signal reset : STD_LOGIC := '1';
signal tick  : STD_LOGIC;
constant CLK_PERIOD : time := 10 ns;
--tiempo maximo de espera
constant MAX_ESPERA: time := 50 ms;

begin
uut: prescaler
port map (
clk => clk,
reset => reset,
tick => tick
);
clk <= not clk after CLK_PERIOD / 2;

--comprobar que dura un ciclo de reloj
ancho_proc: process (clk)
variable previo : STD_LOGIC := '0';
begin
if rising_edge(clk) then
assert not (tick = '1' and previo = '1')
report "Error: tick dura mas de un ciclo de reloj"
severity error;
previo := tick;
end if;
end process;

stim_proc: process
variable t1, t2, t3 : time;
variable p1, p2     : time;
begin
--reset incial
reset <= '1';
wait for 5 * CLK_PERIOD;
reset <= '0';

--prueba 1: medir el periodo entre ticks consecutivos
wait until tick = '1' for MAX_ESPERA;
assert tick = '1'
report "Error: no aparece el primer tick (timeout)"
severity failure;
t1 := now;

wait for CLK_PERIOD;
wait until tick = '1' for MAX_ESPERA;
assert tick = '1'
report "Error: no aparece el segundo tick (timeout)"
severity failure;
t2 := now;

wait for CLK_PERIOD;
wait until tick = '1' for MAX_ESPERA;
assert tick = '1'
report "Error: no aparece el tercer tick (timeout)"
severity failure;
t3 := now;

p1 := t2 - t1;
p2 := t3 - t2;
report "Periodo entre ticks: " & time'image(p1) & " y " & time'image(p2) severity note;
report "Divisor aproximado: " & integer'image(p1 / CLK_PERIOD) & " ciclos de reloj" severity note;
assert p1 = p2
report "Error: el periodo entre ticks no es constante"
severity error;

--prueba 2: reset a mitad de la cuenta
wait for p1 / 2;
reset <= '1';
wait for 2 * CLK_PERIOD;
reset <= '0';
t1 := now;

wait until tick = '1' for MAX_ESPERA;
assert tick = '1'
report "Error: no aparece tick tras el reset (timeout)"
severity failure;
report "Primer tick tras el reset a los " & time'image(now - t1) & " (esperado aprox. " & time'image(p1) & ")"
severity note;

report "Simulacion terminada" severity note;
wait;
end process;

end Behavioral;