----------------------------------------------------------------------------------
-- Module Name: contador_intentos_tb - Behavioral
-- Description: Comprueba la cuenta de fallos, el acierto y el reset.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity contador_intentos_tb is
end contador_intentos_tb;

architecture Behavioral of contador_intentos_tb is

    signal clk            : STD_LOGIC := '0';
    signal reset          : STD_LOGIC := '1';
    signal intento_ok     : STD_LOGIC := '0';
    signal intento_err    : STD_LOGIC := '0';
    signal ultimo_intento : STD_LOGIC;
    constant CLK_PERIOD : time := 10 ns;

begin

    uut: entity work.contador_intentos
        generic map ( MAX_FALLOS => 3)
        port map ( clk => clk,
                   reset => reset,
                   intento_ok => intento_ok,
                   intento_err => intento_err,
                   ultimo_intento => ultimo_intento);

    clk <= not clk after CLK_PERIOD / 2;

    stim_proc: process
        -- pulso de un ciclo; las entradas cambian en el flanco de bajada
        procedure pulso (signal s : out STD_LOGIC) is
        begin
            wait until falling_edge(clk);
            s <= '1';
            wait until falling_edge(clk);
            s <= '0';
        end procedure;

        procedure comprueba (esperado : in STD_LOGIC; texto : in STRING) is
        begin
            assert ultimo_intento = esperado
                report "Error: " & texto severity error;
        end procedure;
    begin
        wait for 3 * CLK_PERIOD;
        wait until falling_edge(clk);
        reset <= '0';
        comprueba('0', "activo tras el reset");

        -- prueba 1: tres fallos seguidos
        pulso(intento_err); comprueba('0', "activo con 1 fallo");
        pulso(intento_err); comprueba('1', "no se activa con 2 fallos");
        wait for 10 * CLK_PERIOD;
        comprueba('1', "no se mantiene sin nuevos intentos");
        pulso(intento_err); comprueba('0', "no vuelve a 0 tras el tercer fallo");

        -- prueba 2: un acierto borra los fallos
        pulso(intento_err); pulso(intento_err);
        pulso(intento_ok);  comprueba('0', "el acierto no borra los fallos");
        pulso(intento_err); comprueba('0', "quedan fallos anteriores al acierto");

        -- prueba 3: el reset borra los fallos
        pulso(intento_err); comprueba('1', "no se activa con 2 fallos");
        pulso(reset);       comprueba('0', "el reset no borra los fallos");

        report "Simulacion terminada" severity note;
        wait;
    end process;

end Behavioral;
