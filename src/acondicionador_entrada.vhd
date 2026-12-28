----------------------------------------------------------------------------------
-- Module Name: acondicionador_entrada - Structural
-- Description: Prepara la senal de un pulsador para usarla dentro del sistema:
--              sincronizador -> antirrebote -> detector de flanco.
--              Da un pulso de un ciclo por cada pulsacion.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity acondicionador_entrada is
    Generic ( N_TICKS : positive := 20);
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           tick : in STD_LOGIC;
           btn_raw : in STD_LOGIC;
           btn_pulse : out STD_LOGIC);
end acondicionador_entrada;

architecture Structural of acondicionador_entrada is

    signal btn_sync   : STD_LOGIC;
    signal btn_limpio : STD_LOGIC;

begin

    sincro: entity work.sincronizador
        port map ( clk => clk,
                   reset => reset,
                   async_in => btn_raw,
                   sync_out => btn_sync);

    filtro: entity work.antirrebote
        generic map ( N_TICKS => N_TICKS)
        port map ( clk => clk,
                   reset => reset,
                   tick => tick,
                   din => btn_sync,
                   dout => btn_limpio);

    flanco: entity work.detector_flanco
        port map ( clk => clk,
                   reset => reset,
                   din => btn_limpio,
                   pulse => btn_pulse);

end Structural;
