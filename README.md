
# SPI Master Controller — Verilog RTL Design

An 8-bit SPI Master Controller implemented in Verilog HDL, supporting SPI Mode 0 communication with full-duplex data transfer.

## Project Overview

This project implements a modular SPI Master Controller using Verilog.

The controller communicates with an SPI Slave using four standard SPI signals and supports configurable clock timing through a clock divider.

## Features

- SPI Mode 0 (CPOL = 0, CPHA = 0)
- 8-bit data transmission and reception
- MSB-first communication
- Full-duplex operation
- Configurable clock divider
- Active-low Chip Select (`cs_n`)
- Synchronous active-high reset
- FSM-based control architecture
- Independent TX and RX shift registers
- START request ignored while BUSY

## Architecture

The design consists of five RTL modules:

| Module | Responsibility |
|---|---|
| `spi_master.v` | Top-level integration |
| `spi_fsm.v` | Transaction control |
| `spi_clock_divider.v` | Clock-enable tick generation |
| `spi_mode0_timing.v` | SPI Mode 0 timing control |
| `spi_shift_register.v` | Serial data transmission and reception |

## SPI Mode 0 Operation

- CPOL = 0: SCLK remains LOW when idle.
- CPHA = 0: Data is sampled on the rising edge.
- MOSI changes on the falling edge.
- Data is transmitted MSB first.

## Project Structure

```text
SPI_Master_Controller/
│
├── rtl/
│   ├── spi_master.v
│   ├── spi_fsm.v
│   ├── spi_clock_divider.v
│   ├── spi_mode0_timing.v
│   └── spi_shift_register.v
│
├── tb/
│   ├── tb_spi_master.v
│   ├── tb_spi_clock_divider.v
│   ├── tb_spi_shift_register.v
│   ├── tb_spi_fsm.v
│   ├── tb_spi_mode0_timing.v
│   ├── tb_spi_reset.v
│   ├── tb_spi_multiple.v
│   └── tb_spi_busy.v
│
├── sim/
├── synth/
├── docs/
│   ├── 01_design_specification.md
│   ├── 02_architecture.md
│   ├── 03_fsm_design.md
│   ├── 04_timing_diagram.md
│   └── 05_verification_report.md
│
└── README.md
```

## Simulation

### Requirements

- Icarus Verilog
- GTKWave (optional, for waveform viewing)

### Compile

Run from the project root:

```powershell
iverilog -g2012 -o sim/spi_sim rtl/spi_master.v rtl/spi_fsm.v rtl/spi_clock_divider.v rtl/spi_mode0_timing.v rtl/spi_shift_register.v tb/tb_spi_master.v
```

### Run Simulation

```powershell
vvp sim/spi_sim
```

### View Waveform

```powershell
gtkwave sim/spi_master.vcd
```

The waveform command assumes the testbench generates `sim/spi_master.vcd`.

## Verification

The design has been simulated with testbenches covering:

- Basic SPI communication
- Reset behavior
- BUSY condition handling
- Clock divider operation
- FSM state transitions
- Shift register operation
- Multiple transactions

Basic communication, reset behavior, and BUSY condition tests have demonstrated the expected results. Refer to `docs/05_verification_report.md` for verification details.

## Design Documentation

Detailed documentation is available in the `docs/` directory.

## Future Improvements

- SPI Modes 1, 2, and 3 support
- Configurable data width
- Multiple SPI slave selection
- Synthesis and FPGA implementation
- Timing and resource utilization analysis

## Author

**Sumit Kumar**

Electrical and Electronics Engineering  
Interested in VLSI Design, RTL Design, and Verification.
