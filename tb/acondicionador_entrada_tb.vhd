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

entity acondicionador_entrada_tb is
--  Port ( );
end acondicionador_entrada_tb;

architecture Behavioral of acondicionador_entrada_tb is

component acondicionador_entrada
port (
clk: in  STD_LOGIC;
reset: in  STD_LOGIC;
tick: in  STD_LOGIC;
btn_raw: in  STD_LOGIC;
btn_pulse: out STD_LOGIC
);
end component;

signal clk: STD_LOGIC := '0';
signal reset: STD_LOGIC := '1';
signal tick: STD_LOGIC := '0';
signal btn_raw: STD_LOGIC := '0';
signal btn_pulse: STD_LOGIC;
constant CLK_PERIOD: time := 10 ns;  
constant TICK_CYCLES: integer := 4;      
constant TICK_PERIOD: time := TICK_CYCLES * CLK_PERIOD;
--ticks de espera para que sea estable
constant N_ESTABLE: integer := 100;
signal n_pulsos: integer := 0;

begin
uut: acondicionador_entrada
port map (
clk => clk,
reset => reset,
tick => tick,
btn_raw => btn_raw,
btn_pulse => btn_pulse
);
clk <= not clk after CLK_PERIOD / 2;
--generador de ticks
tick_proc: process
begin
wait until rising_edge(clk);
tick <= '0';
for i in 1 to TICK_CYCLES - 1 loop
wait until rising_edge(clk);
end loop;
tick <= '1';
wait until rising_edge(clk);
tick <= '0';
end process;

--contador de pulsos y comprobacion del funcionamiento
cuenta_proc: process (clk)
variable previo: STD_LOGIC := '0';
begin
if rising_edge(clk) then
if btn_pulse = '1' and previo = '0' then
n_pulsos <= n_pulsos + 1;
end if;
assert not (btn_pulse = '1' and previo = '1')
report "Error: btn_pulse dura mas de un ciclo de reloj"
severity error;
previo := btn_pulse;
end if;
end process;

stim_proc: process
begin
--reset incial
reset <= '1';
wait for 5 * CLK_PERIOD;
reset <= '0';
wait for 5 * TICK_PERIOD;
assert n_pulsos = 0
report "Error: hay pulsos tras el reset" 
severity error;

--prueba 1: pulsacion con rebotes
btn_raw <= '1'; wait for 1 * TICK_PERIOD;
btn_raw <= '0'; wait for 1 * TICK_PERIOD;
btn_raw <= '1'; wait for 1 * TICK_PERIOD;
btn_raw <= '0'; wait for 1 * TICK_PERIOD;
btn_raw <= '1';                          
wait for N_ESTABLE * TICK_PERIOD;
assert n_pulsos = 1
report "Error: se esperaba 1 pulso tras pulsar, hay " &
integer'image(n_pulsos)
severity error;

--prueba 2: mantener pulsado
wait for N_ESTABLE * TICK_PERIOD;
assert n_pulsos = 1
report "Error: pulsos extra con el boton mantenido"
severity error;

--prueba 3: soltar con rebotes
btn_raw <= '0'; wait for 1 * TICK_PERIOD;
btn_raw <= '1'; wait for 1 * TICK_PERIOD;
btn_raw <= '0';
wait for N_ESTABLE * TICK_PERIOD;
assert n_pulsos = 1
report "Error: al soltar se genero un pulso"
severity error;

--prueba 4: segunda pulsacion
btn_raw <= '1';
wait for N_ESTABLE * TICK_PERIOD;
btn_raw <= '0';
wait for N_ESTABLE * TICK_PERIOD;
assert n_pulsos = 2
report "Error: se esperaban 2 pulsos en total, hay " &
integer'image(n_pulsos)
severity error;

--prueba 5: glith muy corto
btn_raw <= '1'; wait for CLK_PERIOD;
btn_raw <= '0';
wait for N_ESTABLE * TICK_PERIOD;
assert n_pulsos = 2
report "Error: un glitch corto genero un pulso"
severity error;

report "Simulacion terminada: " & integer'image(n_pulsos) &" pulsos" severity note;
wait;
end process;

end Behavioral;