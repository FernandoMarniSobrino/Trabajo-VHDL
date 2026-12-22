----------------------------------------------------------------------------------
-- Module Name: temporizador - Behavioral
-- Description: Monoestable programable. Con un pulso en start carga duration
--              (en ticks) y pone busy a 1. Al terminar, busy vuelve a 0 y done
--              vale 1 durante un ciclo de reloj.
--              Es redisparable: otro start durante la cuenta la reinicia.
--              Con ticks de 1 ms, el maximo es 65535 ms (unos 65 s).
--              Si duration = 0, done se activa directamente.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity temporizador is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           tick : in STD_LOGIC;
           start : in STD_LOGIC;
           duration : in STD_LOGIC_VECTOR (15 downto 0);
           busy : out STD_LOGIC;
           done : out STD_LOGIC);
end temporizador;

architecture Behavioral of temporizador is

    signal restante : unsigned (15 downto 0) := (others => '0');
    signal busy_reg : STD_LOGIC := '0';
    signal done_reg : STD_LOGIC := '0';

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                restante <= (others => '0');
                busy_reg <= '0';
                done_reg <= '0';
            else
                done_reg <= '0';  -- por defecto; asi done dura un solo ciclo

                if start = '1' then
                    restante <= unsigned(duration);
                    if unsigned(duration) = 0 then
                        busy_reg <= '0';
                        done_reg <= '1';
                    else
                        busy_reg <= '1';
                    end if;
                elsif busy_reg = '1' and tick = '1' then
                    restante <= restante - 1;
                    if restante = 1 then  -- este era el ultimo tick
                        busy_reg <= '0';
                        done_reg <= '1';
                    end if;
                end if;
            end if;
        end if;
    end process;

    busy <= busy_reg;
    done <= done_reg;

end Behavioral;