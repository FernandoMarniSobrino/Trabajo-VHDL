----------------------------------------------------------------------------------
-- Module Name: sincronizador - Behavioral
-- Description: Sincroniza una entrada asincrona con el reloj usando dos
--              biestables en serie, para evitar problemas de metaestabilidad.
--              La salida sigue a la entrada con 2 flancos de reloj de retardo.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sincronizador is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           async_in : in STD_LOGIC;
           sync_out : out STD_LOGIC);
end sincronizador;

architecture Behavioral of sincronizador is

    signal etapas : STD_LOGIC_VECTOR (1 downto 0) := "00";

    -- Indica a Vivado que son biestables de sincronizacion:
    -- los coloca juntos y no los optimiza
    attribute ASYNC_REG : string;
    attribute ASYNC_REG of etapas : signal is "TRUE";

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                etapas <= "00";
            else
                -- desplaza: entra el dato nuevo y el anterior pasa a la 2a etapa
                etapas <= etapas(0) & async_in;
            end if;
        end if;
    end process;

    sync_out <= etapas(1);

end Behavioral;----------------------------------------------------------------------------------
-- Module Name: sincronizador - Behavioral
-- Description: Sincroniza una entrada asincrona con el reloj usando dos
--              biestables en serie, para evitar problemas de metaestabilidad.
--              La salida sigue a la entrada con 2 flancos de reloj de retardo.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sincronizador is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           async_in : in STD_LOGIC;
           sync_out : out STD_LOGIC);
end sincronizador;

architecture Behavioral of sincronizador is

    signal etapas : STD_LOGIC_VECTOR (1 downto 0) := "00";

    -- Indica a Vivado que son biestables de sincronizacion:
    -- los coloca juntos y no los optimiza
    attribute ASYNC_REG : string;
    attribute ASYNC_REG of etapas : signal is "TRUE";

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                etapas <= "00";
            else
                -- desplaza: entra el dato nuevo y el anterior pasa a la 2a etapa
                etapas <= etapas(0) & async_in;
            end if;
        end if;
    end process;

    sync_out <= etapas(1);

end Behavioral;