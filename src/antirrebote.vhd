----------------------------------------------------------------------------------
-- Module Name: antirrebote - Behavioral
-- Description: La salida solo cambia cuando la entrada lleva N_TICKS ticks
--              seguidos con un valor distinto al de la salida. Si la entrada
--              rebota antes, la cuenta vuelve a empezar.
--              Con ticks de 1 ms y N_TICKS = 20 filtra unos 20 ms.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity antirrebote is
    Generic ( N_TICKS : positive := 20);
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           tick : in STD_LOGIC;
           din : in STD_LOGIC;
           dout : out STD_LOGIC);
end antirrebote;

architecture Behavioral of antirrebote is

    signal cuenta  : integer range 0 to N_TICKS - 1 := 0;
    signal estable : STD_LOGIC := '0';  -- ultimo valor aceptado

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                cuenta  <= 0;
                estable <= '0';
            elsif din = estable then
                -- no hay cambio, o ha sido un rebote: se empieza de nuevo
                cuenta <= 0;
            elsif tick = '1' then
                if cuenta = N_TICKS - 1 then
                    -- ha aguantado el tiempo suficiente: se acepta
                    estable <= din;
                    cuenta  <= 0;
                else
                    cuenta <= cuenta + 1;
                end if;
            end if;
        end if;
    end process;

    dout <= estable;

end Behavioral;