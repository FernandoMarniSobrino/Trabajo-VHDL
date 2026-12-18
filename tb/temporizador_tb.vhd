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

entity temporizador_tb is
--  Port ( );
end temporizador_tb;

architecture Behavioral of temporizador_tb is

component temporizador
port (
clk: in  STD_LOGIC;
reset: in  STD_LOGIC;
tick: in  std_logic;
start: in  STD_LOGIC;
duration: in  STD_LOGIC_VECTOR (15 downto 0);
busy: out STD_LOGIC;
done: out STD_LOGIC
);
end component;
signal clk: STD_LOGIC := '0';
signal reset: STD_LOGIC := '1';
signal tick: STD_LOGIC := '0';
signal start: STD_LOGIC := '0';
signal duration: STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
signal busy: STD_LOGIC;
signal done: STD_LOGIC;
constant CLK_PERIOD: time:=10ns;
constant TICK_CYCLES: integer:=4;

begin
uut: temporizador
port map (
clk => clk,
reset => reset,
tick => tick,
start => start,
duration => duration,
busy => busy,
done => done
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

stim_proc: process
variable t_ini : time;
begin
--reset inicial
reset <= '1';
wait for 5 * CLK_PERIOD;
reset <= '0';
wait for 5 * CLK_PERIOD;
assert busy = '0' and done = '0'
report "Error: tras el reset busy y done deberian estar a 0"
severity error;
--prueba 1: 5 ticks
duration <= x"0005";
wait until rising_edge(clk);
start <= '1';
wait until rising_edge(clk);
start <= '0';
t_ini := now;
wait for 2 * CLK_PERIOD;
assert busy = '1'
report "Error: busy deberia estar a 1 mientras cuenta"
severity error;
--evitar el bloqueo de la simulacion
wait until done = '1' for 20 * TICK_CYCLES * CLK_PERIOD;
assert done = '1'
report "Error: done no se activo (timeout)"
severity error;
report "Prueba 1: done tras " & time'image(now - t_ini) &" (esperado aprox. 5 ticks = " &time'image(5 * TICK_CYCLES * CLK_PERIOD) & ")"
severity note;
wait for 3 * CLK_PERIOD;
assert busy = '0'
report "Error: busy deberia volver a 0 al terminar"
severity error;
--prueba 2: 3 ticks
wait for 5 * CLK_PERIOD;
duration <= x"0003";
wait until rising_edge(clk);
start <= '1';
wait until rising_edge(clk);
start <= '0';
t_ini := now;
wait until done = '1' for 20 * TICK_CYCLES * CLK_PERIOD;
assert done = '1'
report "Error: done no se activo en la prueba 2 (timeout)"
severity error;
report "Prueba 2: done tras " & time'image(now - t_ini)
severity note;
wait for 5 * CLK_PERIOD;
--prueba 3: reset en la mitad
duration <= x"000A";
wait until rising_edge(clk);
start <= '1';
wait until rising_edge(clk);
start <= '0';
wait for 4 * TICK_CYCLES * CLK_PERIOD;
reset <= '1';
wait for 2 * CLK_PERIOD;
reset <= '0';
wait for 2 * CLK_PERIOD;
assert busy = '0' and done = '0'
report "Error: el reset deberia cancelar la cuenta"
severity error;

report "Simulacion terminada" severity note;
wait;
end process;

end Behavioral;