
# SPI Master Controller — Design Specification

## 1. Project Overview

This project implements an 8-bit SPI Master Controller using Verilog HDL.

The controller supports full-duplex serial communication between an SPI Master and an external SPI Slave.

The design follows SPI Mode 0 (CPOL = 0, CPHA = 0).

## 2. Design Features

- SPI Mode 0
- 8-bit data transmission
- MSB-first communication
- Full-duplex communication
- Configurable clock divider
- Active-high synchronous reset
- Active-low chip select
- FSM-based control architecture
- Separate TX and RX shift registers

## 3. SPI Interface Signals

| Signal | Direction | Description |
|---|---|---|
| clk | Input | System clock |
| rst | Input | Active-high synchronous reset |
| start | Input | Starts SPI transaction |
| tx_data[7:0] | Input | Data transmitted by Master |
| miso | Input | Data received from Slave |
| rx_data[7:0] | Output | Received data |
| busy | Output | Indicates active transaction |
| done | Output | Indicates transaction completion |
| sclk | Output | SPI serial clock |
| mosi | Output | Master Out Slave In |
| cs_n | Output | Active-low Slave select |

## 4. SPI Mode 0 Operation

- CPOL = 0: SCLK remains LOW when idle.
- CPHA = 0: Data is sampled on the rising edge.
- Data is shifted on the falling edge.
- Data is transmitted MSB first.

## 5. Clock Divider

The SPI clock is controlled using a configurable HALF_PERIOD parameter.

The divider generates a clock-enable pulse called `tick`.

The internal system clock remains the main clock for sequential logic.

## 6. Data Transfer

Each transaction transfers 8 bits.

During transmission:
- TX shift register sends data through MOSI.
- RX shift register collects data through MISO.
- Both operations occur simultaneously.

## 7. Reset Behavior

The controller uses an active-high synchronous reset.

When reset is asserted:
- FSM returns to IDLE.
- SCLK becomes LOW.
- TX and RX registers are cleared.
- BUSY and DONE become LOW.
- CS_N becomes HIGH.

## 8. Project Verification

The design has been tested using Icarus Verilog and GTKWave.

Verification includes:
- Basic SPI communication
- Clock divider testing
- Shift register testing
- FSM testing
- Reset testing
- Multiple consecutive transactions
- START request while BUSY

## 9. Development Tools

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code
