# Engineering review and corrections

## Source and scope

The supplied 13-page 2025 course report documents a Verilog UART/FIFO simulation and a separate Arduino Uno/LCD exercise. The PDF contains the top module, a testbench and Arduino sketch, but not the full transmitter, receiver or FIFO definitions. The repository supplies newly written implementations of these missing modules, rather than claiming to recover the original Vivado project.

| Original issue | Revised implementation |
|---|---|
| TX 9600 baud vs RX 115200 baud (pp. 6–7) | Shared `BAUD` and `CLK_FREQ` parameters. |
| `.tx_done(tx_busy)` (p. 7) | Distinct `tx_busy` level and `tx_done` one-cycle pulse. |
| `wait(tx_busy == 0)` can pass before a transmission if the signal is not truly busy (pp. 10–11) | Drive requests on falling edges, check busy assertion, wait for completion and verify output. |
| Original stimulus reads only one byte and does not check its value (pp. 10–11) | Read and compare every expected byte; check FIFO flags. |
| `End` and a possibly commented-out `rd_en = 1` (p. 11) | Syntactically consistent, separate read statements. |
| Idle waveform (p. 2) interpreted as validation | Explicitly documented as diagnostic only. |
| Described FIFO as draining during TX (p. 3) | FIFO is after RX; it fills on valid reception and drains only on accepted read. |
| `lcd.print("UART Ready")` described as TX payload; report mentions `Serial.write()` although displayed sketch receives (pp. 3–5) | LCD status is local; serial input comes from the host. |
| Dynamic `String`, blocking line read, display row clearing by 17 spaces (pp. 4–5) | Fixed 16-character buffer; process available bytes; pad exactly 16 columns. |
| Serial Monitor timing treated as waveform replacement (p. 5) | Host/software timestamps do not measure individual UART edges. Use a logic analyzer or oscilloscope for electrical timing. |

## Interface contract

All RTL blocks use the same positive-edge clock and synchronous active-high reset. `tx_start` is accepted when `tx_busy` is low; a request while busy is ignored. Pulse `tx_start` for one cycle. `tx_done` pulses when the stop bit has completed. `rx_done` pulses after a valid stop-bit sample; the FIFO accepts the byte on the following rising edge when space is available. `framing_error` pulses on a low stop-bit sample and the invalid byte is not queued. The RX samples the asynchronous input after a two-flop synchronizer.

FIFO `dout` is registered: it updates at the edge accepting `rd_en` and holds its last value until another successful read. Reset sets it to zero. `empty` and `full` reflect occupancy, not whether `dout` holds a previously read byte. `overflow` and `underflow` indicate rejected operations in the preceding clock cycle (consecutive rejected requests keep the flag asserted). A full FIFO accepts simultaneous read/write; an empty FIFO accepts the write but rejects the read. A write on a full FIFO without a read is dropped. There is no hardware flow control, parity checking, or backpressure on serial reception. Parameter requirements: positive clock/baud, at least 16 clock cycles per bit, FIFO depth and width at least one. Target configuration has much more than 16 clocks per bit.

## Timing

50 MHz yields a 20 ns clock period. The rounded divider is 5,208 clocks/bit (104.16 us per bit, 1.0416 ms per 10-bit frame). Ideal 9600 baud yields 104.1667 us and 1.041667 ms respectively. At nominal framing, maximum raw payload throughput is 960 bytes/s, without inter-frame gaps. The FIFO capacity is 16 bytes; its capacity corresponds to about 16.7 ms of continuous frames starting empty and without reads. It absorbs short service delays but does not increase the UART line rate.

`0x55` produces start=0, data=1,0,1,0,1,0,1,0, stop=1. `0xA3` produces start=0, data=1,1,0,0,0,1,0,1, stop=1.

## Remaining validation

Run `make test`, inspect the VCD, and retain real logs before changing the verification status. For FPGA hardware, select a board, establish the clock frequency, add pin and clock constraints, check synthesis and timing, and measure the serial output with appropriate voltage levels. For Arduino, compile and upload the revised sketch, check short/long/empty lines and measure TX/RX timing using a logic analyzer if required. The original LCD photograph cannot establish successful operation of the corrected RTL or firmware.
