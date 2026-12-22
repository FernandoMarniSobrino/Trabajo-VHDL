----------------------------------------------------------------------------------
-- Module Name: detector_flanco - Behavioral
-- Description: Genera un pulso de un solo ciclo de reloj cuando din pasa
--              de 0 a 1. No hace nada en el flanco de bajada.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity detector_flanco is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           din : in STD_LOGIC;
           pulse : out STD_LOGIC);
end detector_flanco;

architecture Behavioral of detector_flanco is

    signal din_ant   : STD_LOGIC := '0';  -- valor de din en el ciclo anterior
    signal pulse_reg : STD_LOGIC := '0';

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                din_ant   <= '0';
                pulse_reg <= '0';
            else
                -- hay flanco de subida si ahora vale 1 y antes valia 0
                pulse_reg <= din and not din_ant;
                din_ant   <= din;
            end if;
        end if;
    end process;

    pulse <= pulse_reg;

end Behavioral;
