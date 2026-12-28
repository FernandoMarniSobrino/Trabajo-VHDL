----------------------------------------------------------------------------------
-- Module Name: codificador_botones - Behavioral
-- Description: Convierte el pulso de uno de los 4 pulsadores en un digito de
--              2 bits (code), con valid a 1 durante un ciclo.
--              Si llegan varios pulsos en el mismo ciclo, no hay digito valido:
--              valid se queda a 0 y multi vale 1 durante un ciclo.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity codificador_botones is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           pulse_cb : in STD_LOGIC_VECTOR (3 downto 0);
           valid : out STD_LOGIC;
           multi : out STD_LOGIC;
           code : out STD_LOGIC_VECTOR (1 downto 0));
end codificador_botones;

architecture Behavioral of codificador_botones is
begin

    process (clk)
    begin
        if rising_edge(clk) then
            valid <= '0';
            multi <= '0';
            if reset = '1' then
                code <= "00";
            else
                case pulse_cb is
                    when "0000" => null;  -- nadie ha pulsado
                    when "0001" => code <= "00"; valid <= '1';
                    when "0010" => code <= "01"; valid <= '1';
                    when "0100" => code <= "10"; valid <= '1';
                    when "1000" => code <= "11"; valid <= '1';
                    when others => multi <= '1';
                end case;
            end if;
        end if;
    end process;

end Behavioral;
