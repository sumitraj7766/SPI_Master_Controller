
# SPI Master Controller — Architecture

## 1. Overview

The SPI Master Controller is divided into five main RTL modules:

1. spi_master
2. spi_fsm
3. spi_clock_divider
4. spi_mode0_timing
5. spi_shift_register

The top-level module connects all submodules.

## 2. Module Description

### 2.1 SPI Master (Top Module)

- Integrates all submodules.
- Connects control and data signals.
- Provides the external SPI interface.

### 2.2 SPI FSM

Controls the transaction sequence using three states:

- IDLE
- TRANSFER
- COMPLETE

Generates:
- load
- busy
- done
- cs_n

### 2.3 SPI Clock Divider

- Divides the system clock timing.
- Generates periodic tick enable pulses.
- Uses the HALF_PERIOD parameter.

### 2.4 SPI Mode 0 Timing Controller

- Generates SPI SCLK.
- Controls TX shifting.
- Controls RX sampling.
- Maintains the bit counter.
- Generates transfer_done.

### 2.5 SPI Shift Register

Contains two independent 8-bit registers:

**TX Shift Register**
- Loads parallel TX data.
- Shifts data toward MOSI.
- Transmits MSB first.

**RX Shift Register**
- Samples MISO.
- Shifts received bits into the register.
- Provides parallel RX data.

## 3. Internal Signal Connections

| Signal | Function |
|---|---|
| load | Loads TX data and clears RX register |
| tick | Timing enable pulse |
| tx_shift | Enables TX shifting |
| rx_sample | Enables RX sampling |
| transfer_done | Signals completion to FSM |
| bit_count | Tracks received/transmitted bits |

## 4. Data Flow

1. External start request enters the FSM.
2. FSM activates the TRANSFER state.
3. TX data is loaded into the TX shift register.
4. Clock divider generates tick pulses.
5. Timing controller generates SPI clock transitions.
6. TX register sends bits through MOSI.
7. RX register samples bits from MISO.
8. After eight bits, the FSM enters COMPLETE.
9. The controller returns to IDLE.

## 5. Architecture Benefits

- Modular RTL design.
- Independent TX and RX datapaths.
- Reusable submodules.
- Clear separation of control and data paths.
- Clock-enable-based timing control.
