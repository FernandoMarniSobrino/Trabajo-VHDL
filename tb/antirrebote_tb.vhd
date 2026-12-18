----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.12.2026 18:00:13
-- Design Name: 
-- Module Name: antirrebote_tb - Behavioral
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

entity antirrebote_tb is
--  Port ( );
end antirrebote_tb;

architecture Behavioral of antirrebote_tb is

component antirrebote
port (
clk: in  STD_LOGIC;
reset: in  STD_LOGIC;
tick: in  STD_LOGIC;
din: in  STD_LOGIC;
dout: out STD_LOGIC
);
end component;
signal clk: STD_LOGIC := '0';
signal reset: STD_LOGIC := '1';
signal tick: STD_LOGIC := '0';
signal din: STD_LOGIC := '0';
signal dout: STD_LOGIC;
constant CLK_PERIOD: time:=10ns;
constant TICK_CYCLES: integer:=4;
constant TICK_PERIOD: time:=TICK_CYCLES*CLK_PERIOD;
--tiempo maximo para dout
constant MAX_ESPERA: time:= 200 * TICK_PERIOD;

begin

uut: antirrebote
port map (
clk   => clk,
reset => reset,
tick  => tick,
din   => din,
dout  => dout
);
clk <= not clk after CLK_PERIOD / 2;
--generador de pulsos de 1 ciclo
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

stim_proc: process
variable t_ini : time;
begin
--reset inicial
reset <= '1';
wait for 5 * CLK_PERIOD;
reset <= '0';
wait for 5 * TICK_PERIOD;
assert dout = '0'
report "Error: dout deberia ser 0 tras el reset"
severity error;
--prueba 1: rebotes cortos
din <= '1'; wait for 1 * TICK_PERIOD;
din <= '0'; wait for 1 * TICK_PERIOD;
din <= '1'; wait for 1 * TICK_PERIOD;
din <= '0'; wait for 3 * TICK_PERIOD;
assert dout = '0'
report "Error: dout ha reaccionado a rebotes cortos"
severity error;
--prueba 2: pulsacion estable
din <= '1';
t_ini := now;
wait until dout = '1' for MAX_ESPERA;
assert dout = '1'
report "Error: dout no paso a 1 con din estable (timeout)"
severity error;
report "Pulsacion aceptada tras " & time'image(now - t_ini)
severity note;
wait for 5 * TICK_PERIOD;
--prueba 3: rebotes al soltar
din <= '0'; wait for 1 * TICK_PERIOD;
din <= '1'; wait for 1 * TICK_PERIOD;
din <= '0'; wait for 1 * TICK_PERIOD;
din <= '1'; wait for 3 * TICK_PERIOD;
assert dout = '1'
report "Error: dout ha reaccionado a rebotes al soltar"
severity error;
--prueba 4: soltado estable
din <= '0';
t_ini := now;
wait until dout = '0' for MAX_ESPERA;
assert dout = '0'
report "Error: dout no volvio a 0 con din estable (timeout)"
severity error;
report "Soltado aceptado tras " & time'image(now - t_ini)
severity note;
wait for 5 * TICK_PERIOD;
--prueba 5: reset con la salida a 1
din <= '1';
wait until dout = '1' for MAX_ESPERA;
reset <= '1';
wait for 2 * CLK_PERIOD;
reset <= '0';
din <= '0';
wait for 2 * CLK_PERIOD;
assert dout = '0'
report "Error: el reset deberia poner dout a 0"
severity error;

report "Simulacion terminada" severity note;
wait;
end process;
    
end Behavioral;
