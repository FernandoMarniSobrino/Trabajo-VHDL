# Arquitectura de la clave secreta

El usuario pulsa cuatro botones en orden. Si la secuencia es correcta se enciende `LED[0]`; si no, `LED[1]`.
El resultado solo se da tras el cuarto dígito, para no revelar en cuál se ha fallado.
Tras tres intentos fallidos seguidos, el sistema se bloquea 10 s e ignora los botones. Agotar el tiempo también cuenta como fallo.

## Diagrama de bloques

```mermaid
flowchart LR
    RST([cpu_resetn]) --> SR[sincronizador] -->|reset| TODOS([todos los bloques])
    CLK([CLK 100 MHz]) --> PRE[prescaler]
    BTN(["BTN[3:0]"]) --> ACO

    subgraph ACO["acondicionador_entrada (x4)"]
        direction LR
        S[sincronizador] --> A[antirrebote] --> D[detector_flanco]
    end

    PRE -->|tick 1 ms| ACO
    PRE -->|tick 1 ms| TMP
    ACO -->|"pulsos[3:0]"| COD[codificador_botones]
    COD -->|valid, code| FSM

    subgraph FSM["fsm_clave"]
        CMP[comparador_clave]
    end

    FSM -->|timer_start, timer_duration| TMP[temporizador]
    TMP -->|timer_done| FSM
    FSM -->|intento_ok, intento_err| CNT[contador_intentos]
    CNT -->|ultimo_intento| FSM
    FSM -->|led_ok, led_err, state_dbg| LED(["LED[4:0]"])
```

Todo el sistema usa el mismo reloj de 100 MHz. `tick` no es un reloj, sino una señal de habilitación.

## Máquina de estados (Moore)

```mermaid
stateDiagram-v2
    [*] --> REPOSO
    REPOSO --> CARGA_ESPERA: valid
    CARGA_ESPERA --> ESPERA
    ESPERA --> CARGA_ESPERA: valid, no es el 4º dígito
    ESPERA --> CARGA_OK: valid, 4º dígito y todos bien
    ESPERA --> CARGA_ERR: fallo y ultimo_intento = 0
    ESPERA --> CARGA_BLOQUEO: fallo y ultimo_intento = 1
    CARGA_OK --> OK
    CARGA_ERR --> ERR
    OK --> REPOSO: timer_done
    ERR --> REPOSO: timer_done
    CARGA_BLOQUEO --> BLOQUEO
    BLOQUEO --> REPOSO: timer_done
```

Aquí `fallo` es completar los 4 dígitos con alguno mal, o agotar el tiempo (`timer_done`).

| Estado | `state_dbg` | `timer_start` | `timer_duration` | `led_ok` | `led_err` |
|---|---|---|---|---|---|
| REPOSO | 000 | 0 | 0 | 0 | 0 |
| CARGA_ESPERA | 001 | 1 | `T_DIGITO` (5 s) | 0 | 0 |
| ESPERA | 010 | 0 | 0 | 0 | 0 |
| CARGA_OK | 011 | 1 | `T_OK` (3 s) | 1 | 0 |
| OK | 100 | 0 | 0 | 1 | 0 |
| CARGA_ERR | 101 | 1 | `T_ERR` (2 s) | 0 | 1 |
| ERR | 110 | 0 | 0 | 0 | 1 |
| CARGA_BLOQUEO | 111 | 1 | `T_BLOQUEO` (10 s) | 0 | 1 |
| BLOQUEO | 111 | 0 | 0 | 0 | 1 |

`CARGA_BLOQUEO` y `BLOQUEO` comparten código porque el primero solo dura un ciclo de reloj.
`intento_ok` vale 1 en `CARGA_OK`; `intento_err`, en `CARGA_ERR` y `CARGA_BLOQUEO`.

## Entradas y salidas en la placa

| Puerto | Placa | Pin | Función |
|---|---|---|---|
| `CLK` | Reloj de 100 MHz | E3 | Reloj del sistema |
| `cpu_resetn` | CPU RESET | C12 | Reset, activo a nivel bajo |
| `BTN[0]` | BTNU (arriba) | M18 | Dígito `00` |
| `BTN[1]` | BTNL (izquierda) | P17 | Dígito `01` |
| `BTN[2]` | BTNR (derecha) | M17 | Dígito `10` |
| `BTN[3]` | BTND (abajo) | P18 | Dígito `11` |
| `LED[0]` | LD0 | H17 | Clave correcta |
| `LED[1]` | LD1 | K15 | Error o bloqueo |
| `LED[4:2]` | LD4 a LD2 | R18, N14, J13 | Estado de la FSM |

Clave por defecto: arriba, izquierda, derecha, abajo (`"00011011"`). Se cambia con el genérico `CLAVE` de `top_clave`.
