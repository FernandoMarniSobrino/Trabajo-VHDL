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

entity codificador_botones_tb is
--  Port ( );
end codificador_botones_tb;

architecture Behavioral of codificador_botones_tb is

component codificador_botones
port (
clk: in  STD_LOGIC;
reset: in  STD_LOGIC;
pulse_cb: in  STD_LOGIC_VECTOR (3 downto 0);
valid: out STD_LOGIC;
multi: out STD_LOGIC;
code: out STD_LOGIC_VECTOR (1 downto 0)
);
end component;

signal clk: STD_LOGIC := '0';
signal reset: STD_LOGIC := '1';
signal pulse_cb: STD_LOGIC_VECTOR (3 downto 0) := "0000";
signal valid: STD_LOGIC;
signal multi: STD_LOGIC;
signal code: STD_LOGIC_VECTOR (1 downto 0);
constant CLK_PERIOD: time := 10 ns;

begin
uut: codificador_botones
port map (
clk => clk,
reset => reset,
pulse_cb => pulse_cb,
valid => valid,
multi => multi,
code => code
);
clk <= not clk after CLK_PERIOD / 2;

stim_proc: process
--pulso de un ciclo
procedure pulsa (b : in STD_LOGIC_VECTOR (3 downto 0)) is
begin
wait until rising_edge(clk);
pulse_cb <= b;
wait until rising_edge(clk);
pulse_cb <= "0000";
end procedure;
variable boton : STD_LOGIC_VECTOR (3 downto 0);
begin
--reset incial
reset <= '1';
wait for 5 * CLK_PERIOD;
reset <= '0';
wait for 5 * CLK_PERIOD;
assert valid = '0' and multi = '0'
report "Error: valid y multi deberian ser 0 tras el reset"
severity error;

--prueba 1: pulsacion por cada codigo
for i in 0 to 3 loop
boton := "0000";
boton(i) := '1';
pulsa(boton);
wait until valid = '1' for 10 * CLK_PERIOD;
assert valid = '1'
report "Error: valid no se activo para el codigo " &
integer'image(i) & " (timeout)"
severity error;
assert multi = '0'
report "Error: multi activo con una sola pulsacion"
severity error;
assert code = std_logic_vector(to_unsigned(i, 2))
report "Error: code no corresponde al boton " & integer'image(i)
severity error;
wait for 3 * CLK_PERIOD / 2;
assert valid = '0'
report "Error: valid dura mas de un ciclo"
severity error;
wait for 10 * CLK_PERIOD;
end loop;

--prueba 2: dos botones a la vez
pulsa("0110");
wait for CLK_PERIOD / 2;
assert multi = '1' and valid = '0'
report "Error: dos botones a la vez deben dar multi y no valid"
severity error;
wait for 10 * CLK_PERIOD;
--prueba 3: reset en la mitad de una pulsacion
pulsa("1000");
reset <= '1';
wait for 2 * CLK_PERIOD;
reset <= '0';
wait for 2 * CLK_PERIOD;
assert valid = '0' and multi = '0'
report "Error: el reset deberia poner valid y multi a 0"
severity error;

report "Simulacion terminada" severity note;
wait;
end process;

end Behavioral;