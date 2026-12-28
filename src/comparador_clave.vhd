----------------------------------------------------------------------------------
-- Module Name: comparador_clave - Behavioral
-- Description: Guarda la clave secreta y dice si el digito introducido coincide
--              con el que toca en esa posicion. Es puramente combinacional.
--              CLAVE son 4 digitos de 2 bits; el primero es el de la izquierda:
--              "00011011" = 00, 01, 10, 11
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity comparador_clave is
    Generic ( CLAVE : STD_LOGIC_VECTOR (7 downto 0) := "00011011");
    Port ( posicion : in STD_LOGIC_VECTOR (1 downto 0);
           code : in STD_LOGIC_VECTOR (1 downto 0);
           coincide : out STD_LOGIC);
end comparador_clave;

architecture Behavioral of comparador_clave is

    signal digito : STD_LOGIC_VECTOR (1 downto 0);  -- digito esperado

begin

    with posicion select
        digito <= CLAVE(7 downto 6) when "00",
                  CLAVE(5 downto 4) when "01",
                  CLAVE(3 downto 2) when "10",
                  CLAVE(1 downto 0) when others;

    coincide <= '1' when code = digito else '0';

end Behavioral;
