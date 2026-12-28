----------------------------------------------------------------------------------
-- Module Name: contador_intentos - Behavioral
-- Description: Cuenta los intentos fallidos seguidos. ultimo_intento vale 1
--              cuando un fallo mas debe bloquear el sistema.
--              Un acierto pone la cuenta a 0. El fallo que provoca el bloqueo
--              tambien, para empezar de nuevo al terminar el bloqueo.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity contador_intentos is
    Generic ( MAX_FALLOS : positive := 3);
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           intento_ok : in STD_LOGIC;
           intento_err : in STD_LOGIC;
           ultimo_intento : out STD_LOGIC);
end contador_intentos;

architecture Behavioral of contador_intentos is

    signal fallos : integer range 0 to MAX_FALLOS - 1 := 0;

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' or intento_ok = '1' then
                fallos <= 0;
            elsif intento_err = '1' then
                if fallos = MAX_FALLOS - 1 then
                    fallos <= 0;
                else
                    fallos <= fallos + 1;
                end if;
            end if;
        end if;
    end process;

    ultimo_intento <= '1' when fallos = MAX_FALLOS - 1 else '0';

end Behavioral;
