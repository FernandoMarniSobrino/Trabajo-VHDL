----------------------------------------------------------------------------------
-- Module Name: top_clave - Structural
-- Description: Une todos los bloques de la clave secreta.
--              BTN(0) = BTNU (digito 00)    BTN(1) = BTNL (digito 01)
--              BTN(2) = BTNR (digito 10)    BTN(3) = BTND (digito 11)
--              LED(0) = clave correcta      LED(1) = error
--              LED(4 downto 2) = estado de la FSM, para depurar en la placa
--              Los genericos permiten acortar los tiempos al simular.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_clave is
    Generic ( DIVISOR : positive := 100000;  -- 100 MHz / 100000 = tick de 1 ms
              N_TICKS : positive := 20;      -- antirrebote
              CLAVE : STD_LOGIC_VECTOR (7 downto 0) := "00011011";
              T_DIGITO : natural := 5000;    -- maximo entre digitos
              T_OK : natural := 3000;        -- duracion del LED de acierto
              T_ERR : natural := 2000;       -- duracion del LED de error
              T_BLOQUEO : natural := 10000;  -- duracion del bloqueo
              MAX_FALLOS : positive := 3);   -- fallos seguidos para bloquear
    Port ( CLK : in STD_LOGIC;
           cpu_resetn : in STD_LOGIC;
           BTN : in STD_LOGIC_VECTOR (3 downto 0);
           LED : out STD_LOGIC_VECTOR (4 downto 0));
end top_clave;

architecture Structural of top_clave is

    signal reset_async    : STD_LOGIC;
    signal reset          : STD_LOGIC;
    signal tick           : STD_LOGIC;
    signal pulsos         : STD_LOGIC_VECTOR (3 downto 0);
    signal valid          : STD_LOGIC;
    signal code           : STD_LOGIC_VECTOR (1 downto 0);
    signal timer_start    : STD_LOGIC;
    signal timer_duration : STD_LOGIC_VECTOR (15 downto 0);
    signal timer_done     : STD_LOGIC;
    signal intento_ok     : STD_LOGIC;
    signal intento_err    : STD_LOGIC;
    signal ultimo_intento : STD_LOGIC;

begin

    -- El boton CPU_RESETN vale 0 al pulsarlo; dentro usamos reset activo a 1
    reset_async <= not cpu_resetn;

    sincro_reset: entity work.sincronizador
        port map ( clk => CLK,
                   reset => '0',
                   async_in => reset_async,
                   sync_out => reset);

    divisor_1ms: entity work.prescaler
        generic map ( DIVISOR => DIVISOR)
        port map ( clk => CLK,
                   reset => reset,
                   tick => tick);

    entradas: for i in BTN'range generate
        boton: entity work.acondicionador_entrada
            generic map ( N_TICKS => N_TICKS)
            port map ( clk => CLK,
                       reset => reset,
                       tick => tick,
                       btn_raw => BTN(i),
                       btn_pulse => pulsos(i));
    end generate;

    codificador: entity work.codificador_botones
        port map ( clk => CLK,
                   reset => reset,
                   pulse_cb => pulsos,
                   valid => valid,
                   multi => open,
                   code => code);

    control: entity work.fsm_clave
        generic map ( CLAVE => CLAVE,
                      T_DIGITO => T_DIGITO,
                      T_OK => T_OK,
                      T_ERR => T_ERR,
                      T_BLOQUEO => T_BLOQUEO)
        port map ( clk => CLK,
                   reset => reset,
                   valid => valid,
                   code => code,
                   timer_done => timer_done,
                   ultimo_intento => ultimo_intento,
                   timer_start => timer_start,
                   timer_duration => timer_duration,
                   led_ok => LED(0),
                   led_err => LED(1),
                   intento_ok => intento_ok,
                   intento_err => intento_err,
                   state_dbg => LED(4 downto 2));

    intentos: entity work.contador_intentos
        generic map ( MAX_FALLOS => MAX_FALLOS)
        port map ( clk => CLK,
                   reset => reset,
                   intento_ok => intento_ok,
                   intento_err => intento_err,
                   ultimo_intento => ultimo_intento);

    monoestable: entity work.temporizador
        port map ( clk => CLK,
                   reset => reset,
                   tick => tick,
                   start => timer_start,
                   duration => timer_duration,
                   busy => open,
                   done => timer_done);

end Structural;
