
# SPI Master Controller — Timing Diagram

## 1. SPI Mode Configuration

This design implements SPI Mode 0.

| Parameter | Value |
|---|---|
| CPOL | 0 |
| CPHA | 0 |
| Idle SCLK | LOW |
| Sampling edge | Rising edge |
| Shifting edge | Falling edge |
| Data order | MSB first |

## 2. Clock Operation

- SCLK remains LOW when the controller is idle.
- The first active clock transition is LOW to HIGH.
- MISO is sampled on rising edges.
- MOSI is updated on falling edges.

## 3. Example Data Transfer

Master TX data: 10110010

Slave TX data: 11001010

| Clock | MOSI | MISO |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 0 | 1 |
| 3 | 1 | 0 |
| 4 | 1 | 0 |
| 5 | 0 | 1 |
| 6 | 0 | 0 |
| 7 | 1 | 1 |
| 8 | 0 | 0 |

## 4. Transfer Sequence

1. Master asserts CS_N LOW.
2. Master presents the first TX bit on MOSI.
3. On the rising SCLK edge, the Master samples MISO.
4. On the falling SCLK edge, the Master shifts TX data.
5. The process repeats until eight bits are transferred.
6. The controller completes the transaction and deasserts CS_N.

## 5. Clock Divider

The SPI clock timing is controlled by the HALF_PERIOD parameter.

The divider generates a one-system-clock-cycle tick pulse.

For HALF_PERIOD = 3:

- System clock period = 10 ns.
- SPI clock half-period = 30 ns.
- SPI clock period = 60 ns.
- SPI clock frequency = approximately 16.67 MHz.

## 6. Timing Verification

The timing behavior was checked using Icarus Verilog and GTKWave.

The integrated test verified:
- Eight-bit transfer.
- Rising-edge MISO sampling.
- Falling-edge MOSI shifting.
- Correct received and transmitted bytes.
