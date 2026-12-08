
# SPI Master Controller — FSM Design

## 1. Overview

The SPI Master Controller uses a synchronous Finite State Machine (FSM) to control SPI transactions.

The FSM has three states:

- IDLE
- TRANSFER
- COMPLETE

## 2. State Encoding

| State | Encoding | Description |
|---|---|---|
| IDLE | 2'b00 | Waits for start request |
| TRANSFER | 2'b01 | Performs 8-bit SPI communication |
| COMPLETE | 2'b10 | Indicates transaction completion |

## 3. State Transitions

### IDLE

- Initial state after reset.
- Waits for start = 1.
- When start is asserted, moves to TRANSFER.
- Generates load to load TX data.

### TRANSFER

- busy = 1.
- cs_n = 0.
- SPI communication takes place.
- Remains in TRANSFER while transfer_done = 0.
- Moves to COMPLETE when transfer_done = 1.

### COMPLETE

- done = 1.
- busy = 0.
- cs_n = 1.
- Returns to IDLE on the next clock cycle.

## 4. State Transition Table

| Current State | Condition | Next State |
|---|---|---|
| IDLE | start = 0 | IDLE |
| IDLE | start = 1 | TRANSFER |
| TRANSFER | transfer_done = 0 | TRANSFER |
| TRANSFER | transfer_done = 1 | COMPLETE |
| COMPLETE | Any condition | IDLE |

## 5. Output Logic

| Output | Condition |
|---|---|
| load | IDLE and start = 1 |
| busy | TRANSFER |
| done | COMPLETE |
| cs_n | Not in TRANSFER |

## 6. Reset Behavior

The FSM uses an active-high synchronous reset.

When rst = 1, the FSM enters IDLE.

## 7. Verification

FSM behavior was tested using a dedicated testbench.

Verified transitions:

IDLE -> TRANSFER -> COMPLETE -> IDLE

Additional verification checked that a START request during TRANSFER does not interrupt the active transaction.
