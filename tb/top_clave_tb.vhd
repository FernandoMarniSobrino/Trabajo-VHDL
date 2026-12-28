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
generic (
DIVISOR: positive;
N_TICKS: positive;
T_DIGITO: natural;
T_OK: natural;
T_ERR: natural;
T_BLOQUEO: natural;
MAX_FALLOS: positive
);
port (
CLK: in  STD_LOGIC;
cpu_resetn: in  STD_LOGIC;
BTN: in  STD_LOGIC_VECTOR (3 downto 0);
LED: out STD_LOGIC_VECTOR (4 downto 0)
);
end component;

signal CLK: STD_LOGIC := '0';
signal cpu_resetn: STD_LOGIC := '0';
signal BTN: STD_LOGIC_VECTOR (3 downto 0) := "0000";
signal LED: STD_LOGIC_VECTOR (4 downto 0);
constant CLK_PERIOD : time := 10 ns;

--tiempos acortados: 1 tick = 1 us en vez de 1 ms
constant T_REBOTE: time := 2 us;
constant T_PULSA: time := 30 us;
constant T_SUELTA: time := 30 us;
constant TICKS_DIGITO: natural := 500;
constant TICKS_LED: natural := 200;
constant TICKS_BLOQUEO: natural := 800;

--LED = estado (3 bits) & error & correcto
constant LED_REPOSO: STD_LOGIC_VECTOR (4 downto 0) := "00000";
constant LED_ESPERA: STD_LOGIC_VECTOR (4 downto 0) := "01000";
constant LED_OK: STD_LOGIC_VECTOR (4 downto 0) := "10001";
constant LED_ERR: STD_LOGIC_VECTOR (4 downto 0) := "11010";
constant LED_BLOQUEO: STD_LOGIC_VECTOR (4 downto 0) := "11110";

begin
uut: top_clave
generic map (
DIVISOR => 100,
N_TICKS => 20,
T_DIGITO => TICKS_DIGITO,
T_OK => TICKS_LED,
T_ERR => TICKS_LED,
T_BLOQUEO => TICKS_BLOQUEO,
MAX_FALLOS => 3
)
port map (
CLK => CLK,
cpu_resetn => cpu_resetn,
BTN => BTN,
LED => LED
);
CLK <= not CLK after CLK_PERIOD / 2;

stim_proc: process
--pulsacion con rebotes al pulsar y al soltar
procedure pulsa (b : in STD_LOGIC_VECTOR (3 downto 0)) is
begin
for i in 1 to 2 loop
BTN <= b;      wait for T_REBOTE;
BTN <= "0000"; wait for T_REBOTE;
end loop;
BTN <= b;      wait for T_PULSA;
BTN <= "0000"; wait for T_REBOTE;
BTN <= b;      wait for T_REBOTE;
BTN <= "0000"; wait for T_SUELTA;
end procedure;

procedure comprueba (esperado : in STD_LOGIC_VECTOR (4 downto 0); texto : in STRING) is
begin
assert LED = esperado
report "Error: " & texto & ". LED = " & integer'image(to_integer(unsigned(LED))) &
", esperado " & integer'image(to_integer(unsigned(esperado)))
severity error;
end procedure;

procedure clave_mal is
begin
pulsa("0001"); pulsa("0010"); pulsa("0100"); pulsa("0001");
end procedure;

procedure clave_bien is
begin
pulsa("0001"); pulsa("0010"); pulsa("0100"); pulsa("1000");
end procedure;

procedure pon_reset is
begin
cpu_resetn <= '0';
wait for 10 * CLK_PERIOD;
cpu_resetn <= '1';
wait for 10 * CLK_PERIOD;
end procedure;

begin
pon_reset;
comprueba(LED_REPOSO, "LED encendidos tras el reset");

report "--- Prueba 1: clave correcta ---" severity note;
pulsa("0001"); pulsa("0010"); pulsa("0100");
comprueba(LED_ESPERA, "deberia esperar el cuarto digito");
pulsa("1000");
comprueba(LED_OK, "la clave correcta no da acierto");
wait for TICKS_LED * 1 us;
comprueba(LED_REPOSO, "no vuelve a reposo tras el acierto");

report "--- Prueba 2: ultimo digito mal ---" severity note;
pulsa("0001"); pulsa("0010"); pulsa("0100"); pulsa("0001");
comprueba(LED_ERR, "el ultimo digito mal no da error");
wait for TICKS_LED * 1 us;
comprueba(LED_REPOSO, "no vuelve a reposo tras el error");

report "--- Prueba 3: primer digito mal, solo se avisa al final ---" severity note;
pulsa("1000"); pulsa("0010"); pulsa("0100");
comprueba(LED_ESPERA, "no debe avisar antes del cuarto digito");
pulsa("1000");
comprueba(LED_ERR, "el primer digito mal no da error");
wait for TICKS_LED * 1 us;

report "--- Prueba 4: tiempo agotado ---" severity note;
pon_reset;  --borra los fallos de las pruebas 2 y 3
pulsa("0001");
wait for (TICKS_DIGITO + 20) * 1 us;
comprueba(LED_ERR, "no salta el tiempo maximo entre digitos");
wait for TICKS_LED * 1 us;
comprueba(LED_REPOSO, "no vuelve a reposo tras agotar el tiempo");

report "--- Prueba 5: dos botones a la vez se ignoran ---" severity note;
pulsa("0011");
comprueba(LED_REPOSO, "dos botones a la vez cuentan como digito");

report "--- Prueba 6: boton mantenido cuenta una sola vez ---" severity note;
BTN <= "0001"; wait for 5 * T_PULSA;
BTN <= "0000"; wait for T_SUELTA;
pulsa("0010"); pulsa("0100"); pulsa("1000");
comprueba(LED_OK, "el boton mantenido cuenta mas de una vez");

report "--- Prueba 7: reset a medias y reintento ---" severity note;
pon_reset;
comprueba(LED_REPOSO, "el reset no apaga los LED");
pulsa("0001"); pulsa("0010");
pon_reset;
comprueba(LED_REPOSO, "el reset no cancela el intento");
pulsa("0001"); pulsa("0010"); pulsa("0100"); pulsa("1000");
comprueba(LED_OK, "tras el reset no se acepta la clave");

report "--- Prueba 8: bloqueo tras 3 fallos seguidos ---" severity note;
pon_reset;
for i in 1 to 2 loop
clave_mal;
comprueba(LED_ERR, "los dos primeros fallos no deben bloquear");
wait for TICKS_LED * 1 us;
end loop;
clave_mal;
comprueba(LED_BLOQUEO, "el tercer fallo no bloquea");
clave_bien;
comprueba(LED_BLOQUEO, "el bloqueo no ignora los botones");
wait for TICKS_BLOQUEO * 1 us;
comprueba(LED_REPOSO, "no termina el bloqueo");
clave_mal;
comprueba(LED_ERR, "tras el bloqueo no se empieza a contar de cero");
wait for TICKS_LED * 1 us;

report "--- Prueba 9: un acierto borra los fallos ---" severity note;
clave_mal;
wait for TICKS_LED * 1 us;
clave_bien;
comprueba(LED_OK, "no se acepta la clave en el ultimo intento");
wait for TICKS_LED * 1 us;
for i in 1 to 2 loop
clave_mal;
comprueba(LED_ERR, "el acierto no ha borrado los fallos");
wait for TICKS_LED * 1 us;
end loop;

report "--- Prueba 10: el tiempo agotado cuenta como fallo ---" severity note;
pulsa("0001");
wait for (TICKS_DIGITO + 20) * 1 us;
comprueba(LED_BLOQUEO, "agotar el tiempo no cuenta como tercer fallo");
pon_reset;
comprueba(LED_REPOSO, "el reset no quita el bloqueo");

report "Simulacion terminada" severity note;
wait;
end process;

end Behavioral;
