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

entity detector_flanco_tb is
--  Port ( );
end detector_flanco_tb;

architecture Behavioral of detector_flanco_tb is

component detector_flanco
port (
clk: in  STD_LOGIC;
reset: in  STD_LOGIC;
din: in  STD_LOGIC;
pulse: out STD_LOGIC
);
end component;

signal clk: STD_LOGIC := '0';
signal reset: STD_LOGIC := '1';
signal din: STD_LOGIC := '0';
signal pulse: STD_LOGIC;
constant CLK_PERIOD: time := 10 ns;  
signal n_pulsos: integer := 0;

begin
uut: detector_flanco
port map (
clk => clk,
reset => reset,
din => din,
pulse => pulse
);
clk <= not clk after CLK_PERIOD / 2;

--cuenta los pulsos y que duren un ciclo
cuenta_proc: process (clk)
variable previo : STD_LOGIC := '0';
begin
if rising_edge(clk) then
if pulse = '1' and previo = '0' then
n_pulsos <= n_pulsos + 1;
end if;
assert not (pulse = '1' and previo = '1')
report "Error: pulse dura mas de un ciclo de reloj"
severity error;
previo := pulse;
end if;
end process;

stim_proc: process
begin
--reset inicial
reset <= '1';
wait for 5 * CLK_PERIOD;
reset <= '0';
wait for 5 * CLK_PERIOD;
assert n_pulsos = 0
report "Error: hay pulsos tras el reset" severity error;

--prueba 1: flanco de subida
wait until rising_edge(clk);
din <= '1';
wait for 10 * CLK_PERIOD;
assert n_pulsos = 1
report "Error: se esperaba 1 pulso en el flanco de subida, hay " & integer'image(n_pulsos)
severity error;

--prueba 2: din mantenido a 1
wait for 20 * CLK_PERIOD;
assert n_pulsos = 1
report "Error: pulsos extra con din mantenido a 1"
severity error;

--prueba 3: flanco de bajada
wait until rising_edge(clk);
din <= '0';
wait for 10 * CLK_PERIOD;
assert n_pulsos = 1
report "Error: se genero un pulso en el flanco de bajada"
severity error;

--prueba 4: segundo flanco de subida
wait until rising_edge(clk);
din <= '1';
wait for 10 * CLK_PERIOD;
assert n_pulsos = 2
report "Error: se esperaban 2 pulsos en total, hay " & integer'image(n_pulsos)
severity error;

--prueba 5: din de un solo ciclo
wait until rising_edge(clk);
din <= '0';
wait for 5 * CLK_PERIOD;
wait until rising_edge(clk);
din <= '1';
wait until rising_edge(clk);
din <= '0';
wait for 10 * CLK_PERIOD;
assert n_pulsos = 3
report "Error: un pulso de entrada de 1 ciclo deberia dar 1 pulso, hay " & integer'image(n_pulsos) & " en total"
severity error;

--prueba 6: reset con din a 1
din <= '1';
wait for 5 * CLK_PERIOD;
reset <= '1';
wait for 2 * CLK_PERIOD;
reset <= '0';
wait for 5 * CLK_PERIOD;
report "Prueba 6: pulsos totales = " & integer'image(n_pulsos) & " (si es 5, el detector ve din=1 tras el reset como un flanco nuevo)"
severity note;

report "Simulacion terminada" severity note;
wait;
end process;

end Behavioral;