----------------------------------------------------------------------------------
-- Module Name: fsm_clave - Behavioral
-- Description: Maquina de estados de Moore que controla la clave secreta.
--              Recibe los digitos de uno en uno (valid + code) y solo da el
--              resultado tras el cuarto, para no revelar en cual se ha fallado.
--              Las esperas las hace el temporizador externo: cada estado
--              CARGA_x dura un ciclo y lo dispara con su duracion.
--              Si pasan T_DIGITO ticks sin pulsar a mitad de clave, da error.
--              Si falla cuando ultimo_intento = 1, se bloquea T_BLOQUEO ticks.
--              Las duraciones van en ticks (1 tick = 1 ms).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fsm_clave is
    Generic ( CLAVE : STD_LOGIC_VECTOR (7 downto 0) := "00011011";
              T_DIGITO : natural := 5000;
              T_OK : natural := 3000;
              T_ERR : natural := 2000;
              T_BLOQUEO : natural := 10000);
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           valid : in STD_LOGIC;
           code : in STD_LOGIC_VECTOR (1 downto 0);
           timer_done : in STD_LOGIC;
           ultimo_intento : in STD_LOGIC := '0';  -- otro fallo bloquea
           timer_start : out STD_LOGIC;
           timer_duration : out STD_LOGIC_VECTOR (15 downto 0);
           led_ok : out STD_LOGIC;
           led_err : out STD_LOGIC;
           intento_ok : out STD_LOGIC;   -- un ciclo por cada acierto
           intento_err : out STD_LOGIC;  -- un ciclo por cada fallo
           state_dbg : out STD_LOGIC_VECTOR (2 downto 0));
end fsm_clave;

architecture Behavioral of fsm_clave is

    type t_estado is (REPOSO,        -- espera el primer digito
                      CARGA_ESPERA,  -- dispara el tiempo maximo entre digitos
                      ESPERA,        -- espera el siguiente digito
                      CARGA_OK,      -- dispara el tiempo de acierto
                      OK,            -- clave correcta
                      CARGA_ERR,     -- dispara el tiempo de error
                      ERR,           -- clave incorrecta o tiempo agotado
                      CARGA_BLOQUEO, -- dispara el tiempo de bloqueo
                      BLOQUEO);      -- demasiados fallos: ignora los botones
    signal estado, siguiente : t_estado := REPOSO;

    signal posicion : unsigned (1 downto 0) := "00";  -- digito que toca
    signal fallo    : STD_LOGIC := '0';               -- ya hay algun digito mal
    signal coincide : STD_LOGIC;

begin

    comparador: entity work.comparador_clave
        generic map ( CLAVE => CLAVE)
        port map ( posicion => std_logic_vector(posicion),
                   code => code,
                   coincide => coincide);

    -- Registro de estado, posicion y fallo acumulado
    registro: process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                estado   <= REPOSO;
                posicion <= "00";
                fallo    <= '0';
            else
                estado <= siguiente;

                if estado = CARGA_OK or estado = CARGA_ERR
                   or estado = CARGA_BLOQUEO then
                    -- intento terminado: se prepara el siguiente
                    posicion <= "00";
                    fallo    <= '0';
                elsif valid = '1' and (estado = REPOSO or estado = ESPERA) then
                    posicion <= posicion + 1;
                    fallo    <= fallo or not coincide;
                end if;
            end if;
        end if;
    end process;

    -- Estado siguiente
    transiciones: process (estado, valid, timer_done, posicion, fallo, coincide,
                           ultimo_intento)
    begin
        siguiente <= estado;
        case estado is
            when REPOSO =>
                if valid = '1' then
                    siguiente <= CARGA_ESPERA;
                end if;
            when CARGA_ESPERA =>
                siguiente <= ESPERA;
            when ESPERA =>
                if valid = '1' then
                    if posicion /= 3 then
                        siguiente <= CARGA_ESPERA;
                    elsif fallo = '0' and coincide = '1' then
                        siguiente <= CARGA_OK;
                    elsif ultimo_intento = '1' then
                        siguiente <= CARGA_BLOQUEO;
                    else
                        siguiente <= CARGA_ERR;
                    end if;
                elsif timer_done = '1' then
                    if ultimo_intento = '1' then
                        siguiente <= CARGA_BLOQUEO;
                    else
                        siguiente <= CARGA_ERR;
                    end if;
                end if;
            when CARGA_OK =>
                siguiente <= OK;
            when CARGA_ERR =>
                siguiente <= ERR;
            when CARGA_BLOQUEO =>
                siguiente <= BLOQUEO;
            when OK | ERR | BLOQUEO =>
                if timer_done = '1' then
                    siguiente <= REPOSO;
                end if;
        end case;
    end process;

    -- Salidas: solo dependen del estado (Moore)
    salidas: process (estado)
    begin
        timer_start    <= '0';
        timer_duration <= (others => '0');
        led_ok         <= '0';
        led_err        <= '0';
        intento_ok     <= '0';
        intento_err    <= '0';
        case estado is
            when REPOSO =>
                state_dbg <= "000";
            when CARGA_ESPERA =>
                state_dbg      <= "001";
                timer_start    <= '1';
                timer_duration <= std_logic_vector(to_unsigned(T_DIGITO, 16));
            when ESPERA =>
                state_dbg <= "010";
            when CARGA_OK =>
                state_dbg      <= "011";
                led_ok         <= '1';
                intento_ok     <= '1';
                timer_start    <= '1';
                timer_duration <= std_logic_vector(to_unsigned(T_OK, 16));
            when OK =>
                state_dbg <= "100";
                led_ok    <= '1';
            when CARGA_ERR =>
                state_dbg      <= "101";
                led_err        <= '1';
                intento_err    <= '1';
                timer_start    <= '1';
                timer_duration <= std_logic_vector(to_unsigned(T_ERR, 16));
            when ERR =>
                state_dbg <= "110";
                led_err   <= '1';
            when CARGA_BLOQUEO =>
                -- mismo codigo que BLOQUEO: solo dura un ciclo
                state_dbg      <= "111";
                led_err        <= '1';
                intento_err    <= '1';
                timer_start    <= '1';
                timer_duration <= std_logic_vector(to_unsigned(T_BLOQUEO, 16));
            when BLOQUEO =>
                state_dbg <= "111";
                led_err   <= '1';
        end case;
    end process;

end Behavioral;
