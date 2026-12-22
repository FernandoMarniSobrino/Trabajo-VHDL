----------------------------------------------------------------------------------
-- Module Name: prescaler - Behavioral
-- Description: Genera un pulso (tick) de un ciclo de reloj cada DIVISOR ciclos.
--              Con el reloj de 100 MHz y DIVISOR = 100000 da un tick cada 1 ms.
--              tick NO es un reloj: es una senal de habilitacion, y todo el
--              sistema sigue funcionando con el mismo clk.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity prescaler is
    Generic ( DIVISOR : positive := 100000);
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           tick : out STD_LOGIC);
end prescaler;

architecture Behavioral of prescaler is

    signal cuenta   : integer range 0 to DIVISOR - 1 := 0;
    signal tick_reg : STD_LOGIC := '0';

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                cuenta   <= 0;
                tick_reg <= '0';
            elsif cuenta = DIVISOR - 1 then
                cuenta   <= 0;
                tick_reg <= '1';
            else
                cuenta   <= cuenta + 1;
                tick_reg <= '0';
            end if;
        end if;
    end process;

    tick <= tick_reg;

end Behavioral;