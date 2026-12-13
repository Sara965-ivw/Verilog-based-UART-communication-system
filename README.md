# UART Communication System with FIFO Buffering

**Digital RTL design · Verilog · UART 8N1 · FIFO · Arduino Uno**

A receive-buffered UART loopback system and a separate microcontroller-based serial display demonstration. Originally developed for CE 7111 (Embedded Systems Design, 2025), this repository is a corrected, reproducible reconstruction of the project documented in the original course report.

## Architecture

```mermaid
flowchart LR
    A[Byte + TX start] --> B[UART transmitter]
    B -->|Serial 8N1| C[UART receiver]
    C -->|Decoded byte + RX done| D[16-byte RX FIFO]
    D -->|Registered read| E[Byte output]
    F[50 MHz clock / reset] --> B
    F --> C
    F --> D
```

The transmitter sends an 8-bit byte, least significant bit first, over an internal serial loopback. The receiver validates the stop bit and writes the decoded byte to the receive FIFO. The consumer independently reads the FIFO in arrival order. This is **not** a transmit FIFO or a full-duplex external UART interface.

| Parameter | Configuration |
|---|---|
| RTL language | Verilog (2012-capable simulation tools) |
| Reference clock | 50 MHz |
| Baud rate | 9,600 bit/s |
| UART framing | 8 data bits, no parity, 1 stop bit (8N1) |
| Clock cycles per bit | 5,208 (rounded integer divider) |
| Nominal frame duration | 1.0417 ms |
| Receive FIFO | 16 × 8 bits, parameterizable |
| Reset | Active-high synchronous |

The implemented divider gives 50,000,000 / 5,208 ≈ 9,600.614 bit/s (about +0.0064% nominal baud error). The RX uses a two-flop synchronizer and midpoint sampling, not a 16× oversampling receiver.

## Repository layout

```text
rtl/                     UART TX, RX, FIFO, loopback integration
tb/                     Self-checking simulation testbenches
arduino/UartLcd/        Arduino Uno sketch for serial text display
docs/                   Engineering notes, wiring, report and original evidence
results/                Verification status and expected checks
scripts/                Optional Vivado/XSim batch runner
.github/workflows/      GitHub Actions RTL simulation
Makefile                Local test entry point
```

## Run the RTL simulations

On Ubuntu or WSL:

```bash
sudo apt update
sudo apt install -y iverilog make
make test
```

Each testbench fails with `$fatal` when an assertion fails. `make test` runs three benches. A VCD is produced by the integrated loopback test; open it with `gtkwave build/uart.vcd` (install GTKWave separately if required).

| Testbench | Coverage |
|---|---|
| `uart_top_with_fifo_tb` | Independent 8N1 bit check for `0x55`, loopback `0x55`/`0xA3`, filling and draining 16 entries, overflow/underflow, wraparound |
| `simple_fifo_tb` | Non-power-of-two depth (3), simultaneous operations at full/empty boundaries, order and rejected accesses |
| `uart_rx_tb` | Independent serial stimulus, false-start rejection, invalid stop bit, recovery |

To use Vivado, add `rtl/*.v` as design sources and `tb/*.v` as simulation sources; select `uart_top_with_fifo_tb` as the simulation top. Use **Run All** or a 30 ms simulation limit instead of the default short window. Create a `build` directory in the simulator's working directory for the VCD, or use the included batch script from a Vivado-enabled shell:

```bash
vivado -mode batch -source scripts/run_vivado.tcl
```

No board pin constraints, synthesis utilization report or FPGA timing closure are supplied; these are behavioral RTL simulations.

## Arduino implementation

The original project also used an Arduino Uno and a 16×2 LCD to display text received over the USB serial connection. Open `arduino/UartLcd/UartLcd.ino` in Arduino IDE, select the Uno and its serial port, upload, then open Serial Monitor at 9600 baud with **Newline** selected. Type a message of up to 16 printable ASCII characters.

![Original Arduino LCD demonstration](docs/figures/arduino-lcd.jpg)

*Original project photograph, showing the LCD status and received text (2025). It demonstrates the original Arduino setup, not the revised sketch or the Verilog FIFO.*

The updated sketch uses a fixed-size line buffer and non-blocking character reads, rather than `String` and `readStringUntil()`. The Uno's built-in serial buffering is distinct from the custom RTL FIFO. See [wiring and setup](docs/arduino-wiring.md).

## Original simulation and correction

![Original Vivado idle waveform](docs/figures/original-vivado-idle.png)

*Original report, page 2 (cropped). The line is idle and the FIFO is empty within this captured interval; the figure is diagnostic evidence, not a successful data transfer.*

The original top module used different baud rates for TX and RX (9600 and 115200) and wired `tx_done` to a signal named `tx_busy`. The revised design uses one shared baud parameter, separate busy/completion signals and checks the receive FIFO directly. A nanosecond-scale view cannot establish a full 9600-baud frame, which takes about 1.04 ms.

## Verification status

- **Historical hardware evidence:** original Arduino LCD photograph is included.
- **Historical RTL evidence:** original idle waveform is included; it does not establish successful loopback.
- **Revised RTL:** source and self-checking tests authored from the report; execution is pending because Icarus Verilog, Vivado and Verilator were unavailable in the packaging environment.
- **Revised Arduino firmware:** not compiled or retested on physical hardware here.

The GitHub Actions workflow runs the RTL tests after the first push. No simulated PASS logs, measurements, or FPGA implementation claims are included before execution. See [verification status](results/README.md) and [engineering notes](docs/engineering-notes.md).

## Documentation

- [Corrected technical report (PDF)](docs/UART-FIFO-Technical-Report.pdf)
- [Engineering corrections and limitations](docs/engineering-notes.md)
- [Arduino wiring and validation procedure](docs/arduino-wiring.md)

## Attribution

Based on the 2025 course project supplied by Sara Alshehri. The revised RTL modules, testbenches, Arduino sketch and documentation were reconstructed from the supplied PDF with AI assistance; they are not represented as recovered original source files. No license is assigned in this package; confirm ownership and course/team publication permissions before making the repository public or selecting a license.
