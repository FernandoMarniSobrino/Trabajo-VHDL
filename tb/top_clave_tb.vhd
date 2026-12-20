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

entity top_clave_tb is
--  Port ( );
end top_clave_tb;

architecture Behavioral of top_clave_tb is

component top_clave
port (
CLK: in  STD_LOGIC;
cpu_resetn: in  STD_LOGIC;
BTN: in  STD_LOGIC;
LED: out STD_LOGIC_VECTOR (4 downto 0)
);
end component;

signal CLK: STD_LOGIC := '0';
signal cpu_resetn: STD_LOGIC := '0';   
signal BTN: STD_LOGIC := '0';
signal LED: STD_LOGIC_VECTOR (4 downto 0);
constant CLK_PERIOD : time := 10 ns;  

constant T_REBOTE: time := 50 us;   
constant T_PULSA: time := 30 ms;   
constant T_SUELTA: time := 30 ms;

begin
uut: top_clave
port map (
CLK => CLK,
cpu_resetn => cpu_resetn,
BTN => BTN,
LED => LED
);
CLK <= not CLK after CLK_PERIOD / 2;

--muestra el cambio de led
led_proc: process (LED)
begin
report "LED = " & integer'image(to_integer(unsigned(LED))) & " (" & STD_LOGIC'image(LED(4)) & STD_LOGIC'image(LED(3)) &
STD_LOGIC'image(LED(2)) & STD_LOGIC'image(LED(1)) & STD_LOGIC'image(LED(0)) & ")"
severity note;
end process;

stim_proc: process
--pulsacion realista
procedure pulsa is
begin
BTN <= '1'; wait for T_REBOTE;
BTN <= '0'; wait for T_REBOTE;
BTN <= '1'; wait for T_REBOTE;
BTN <= '0'; wait for T_REBOTE;
BTN <= '1'; wait for T_PULSA;       
BTN <= '0'; wait for T_REBOTE;     
BTN <= '1'; wait for T_REBOTE;
BTN <= '0'; wait for T_SUELTA;      
end procedure;

procedure pon_reset is
begin
cpu_resetn <= '0';
wait for 10 * CLK_PERIOD;
cpu_resetn <= '1';
wait for 10 * CLK_PERIOD;
end procedure;

begin
--reset inicial
pon_reset;
assert LED = "00000"
report "Error: los LED deberian estar apagados tras el reset"
severity error;

--prueba 1: tres pulsaciones seguidas
report "--- Prueba 1: pulsaciones ---" severity note;
for i in 1 to 3 loop
pulsa;
report "Tras la pulsacion " & integer'image(i) & " LED = " & integer'image(to_integer(unsigned(LED)))
severity note;
end loop;

--prueba 2: reset a mitad
report "--- Prueba 2: reset a medias ---" severity note;
pulsa;
pon_reset;
assert LED = "00000"
report "Error: el reset no apaga los LED"
severity error;

--prueba 3: boton mantenido mucho tiempo
report "--- Prueba 3: boton mantenido ---" severity note;
BTN <= '1';
wait for 5 * T_PULSA;
BTN <= '0';
wait for T_SUELTA;
report "Tras boton mantenido LED = " & integer'image(to_integer(unsigned(LED)))
severity note;


report "Simulacion terminada" severity note;
wait;
end process;

end Behavioral;