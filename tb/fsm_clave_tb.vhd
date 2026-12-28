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

entity fsm_clave_tb is
--  Port ( );
end fsm_clave_tb;

architecture Behavioral of fsm_clave_tb is

component fsm_clave
port (
clk: in  STD_LOGIC;
reset: in  STD_LOGIC;
valid: in  STD_LOGIC;
code: in  STD_LOGIC_VECTOR (1 downto 0);
timer_done: in  STD_LOGIC;
ultimo_intento: in  STD_LOGIC;
timer_start: out STD_LOGIC;
timer_duration: out STD_LOGIC_VECTOR (15 downto 0);
led_ok: out STD_LOGIC;
led_err: out STD_LOGIC;
intento_ok: out STD_LOGIC;
intento_err: out STD_LOGIC;
state_dbg: out STD_LOGIC_VECTOR (2 downto 0)
);
end component;

signal clk: STD_LOGIC := '0';
signal reset: STD_LOGIC := '1';
signal valid: STD_LOGIC := '0';
signal code: STD_LOGIC_VECTOR (1 downto 0) := "00";
signal timer_done: STD_LOGIC := '0';
signal ultimo_intento: STD_LOGIC := '0';
signal intento_ok: STD_LOGIC;
signal intento_err: STD_LOGIC;
signal n_ok, n_err: integer := 0;  --ciclos con intento_ok e intento_err a 1
signal timer_start: STD_LOGIC;
signal timer_duration: STD_LOGIC_VECTOR (15 downto 0);
signal led_ok: STD_LOGIC;
signal led_err: STD_LOGIC;
signal state_dbg: STD_LOGIC_VECTOR (2 downto 0);
constant CLK_PERIOD: time := 10 ns;  

type t_clave is array (0 to 3) of STD_LOGIC_VECTOR (1 downto 0);
constant CLAVE : t_clave := ("00", "01", "10", "11");

signal auto_timer : STD_LOGIC := '0';
constant TIMER_CICLOS : integer := 20;

begin
uut: fsm_clave
port map (
clk => clk,
reset => reset,
valid => valid,
code => code,
timer_done => timer_done,
ultimo_intento => ultimo_intento,
timer_start => timer_start,
timer_duration => timer_duration,
led_ok => led_ok,
led_err => led_err,
intento_ok => intento_ok,
intento_err => intento_err,
state_dbg => state_dbg
);
clk <= not clk after CLK_PERIOD / 2;

--modelo simple de temporizador
timer_proc: process
begin
wait until rising_edge(clk) and timer_start = '1';
if auto_timer = '1' then
for i in 1 to TIMER_CICLOS loop
wait until rising_edge(clk);
end loop;
timer_done <= '1';
wait until rising_edge(clk);
timer_done <= '0';
end if;
end process;
--cuenta los intentos que avisa la FSM
intentos_proc: process (clk)
begin
if rising_edge(clk) then
if intento_ok = '1' then n_ok <= n_ok + 1; end if;
if intento_err = '1' then n_err <= n_err + 1; end if;
end if;
end process;
--registra los cambios de estado
estado_proc: process (state_dbg)
begin
report "Estado: " & integer'image(to_integer(unsigned(state_dbg)))
severity note;
end process;

stim_proc: process
procedure digito (c : in STD_LOGIC_VECTOR (1 downto 0)) is
begin
wait until rising_edge(clk);
code  <= c;
valid <= '1';
wait until rising_edge(clk);
valid <= '0';
wait for 5 * CLK_PERIOD;
end procedure;

procedure pon_reset is
begin
reset <= '1';
wait for 3 * CLK_PERIOD;
reset <= '0';
wait for 3 * CLK_PERIOD;
end procedure;

begin
pon_reset;
assert led_ok = '0' and led_err = '0'
report "Error: los LED deberian estar apagados tras el reset"
severity error;

--prueba 1: clave correcta
report "--- Prueba 1: clave correcta ---" severity note;
for i in CLAVE'range loop
digito(CLAVE(i));
end loop;
wait for 10 * CLK_PERIOD;
assert led_ok = '1'
report "Error: la clave correcta no enciende led_ok"
severity error;
assert led_err = '0'
report "Error: led_err activo con clave correcta"
severity error;
pon_reset;

--prueba 2: ultimo digito incorrecto
report "--- Prueba 2: ultimo digito incorrecto ---" severity note;
for i in 0 to CLAVE'high - 1 loop
digito(CLAVE(i));
end loop;
digito(not CLAVE(CLAVE'high));  
wait for 10 * CLK_PERIOD;
assert led_err = '1'
report "Error: un digito incorrecto no enciende led_err"
severity error;
assert led_ok = '0'
report "Error: led_ok activo con clave incorrecta"
severity error;
pon_reset;

--prueba 3: primer digito incorrecto
report "--- Prueba 3: primer digito incorrecto ---" severity note;
digito(not CLAVE(0));
for i in 1 to CLAVE'high loop
digito(CLAVE(i));
end loop;
wait for 10 * CLK_PERIOD;
assert led_ok = '0'
report "Error: led_ok activo con el primer digito mal"
severity error;
pon_reset;

--prueba 4: clave a medias y se acaba el tiempo
report "--- Prueba 4: timeout a mitad de clave ---" severity note;
auto_timer <= '1';
digito(CLAVE(0));
digito(CLAVE(1));
wait for (TIMER_CICLOS + 20) * CLK_PERIOD;
report "Prueba 4: led_ok=" & STD_LOGIC'image(led_ok) & " led_err=" & STD_LOGIC'image(led_err) &
" timer_duration=" & integer'image(to_integer(unsigned(timer_duration)))
severity note;
auto_timer <= '0';
pon_reset;

--prueba 5: reset a la mitad y clave correcta despues
report "--- Prueba 5: reset a medias y reintento ---" severity note;
digito(CLAVE(0));
digito(CLAVE(1));
pon_reset;
for i in CLAVE'range loop
digito(CLAVE(i));
end loop;
wait for 10 * CLK_PERIOD;
assert led_ok = '1'
report "Error: tras el reset no se acepta la clave correcta"
severity error;

--dos aciertos (pruebas 1 y 5) y tres fallos (pruebas 2, 3 y 4)
assert n_ok = 2 and n_err = 3
report "Error: intento_ok/intento_err no dan un ciclo por intento: " &
integer'image(n_ok) & " y " & integer'image(n_err)
severity error;
pon_reset;

--prueba 6: fallo en el ultimo intento
report "--- Prueba 6: bloqueo ---" severity note;
ultimo_intento <= '1';
for i in 0 to CLAVE'high - 1 loop
digito(CLAVE(i));
end loop;
digito(not CLAVE(CLAVE'high));
assert state_dbg = "111" and led_err = '1' and led_ok = '0'
report "Error: el fallo en el ultimo intento no bloquea"
severity error;
for i in CLAVE'range loop
digito(CLAVE(i));
end loop;
assert state_dbg = "111" and led_ok = '0'
report "Error: el bloqueo no ignora los botones"
severity error;
pon_reset;

--prueba 7: acierto en el ultimo intento
report "--- Prueba 7: acierto en el ultimo intento ---" severity note;
for i in CLAVE'range loop
digito(CLAVE(i));
end loop;
assert led_ok = '1'
report "Error: no se acepta la clave en el ultimo intento"
severity error;

report "Simulacion terminada" severity note;
wait;
end process;

end Behavioral;
