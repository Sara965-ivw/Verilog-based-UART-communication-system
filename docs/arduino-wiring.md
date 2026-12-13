# Arduino Uno and 16×2 LCD

The sketch uses the Arduino `LiquidCrystal` library in 4-bit mode. The following is a recommended wiring guide derived from the original constructor, not a claim that every original physical connection was recorded.

| LCD pin (standard HD44780-compatible module) | Connection |
|---|---|
| 1 VSS | GND |
| 2 VDD | 5 V (verify module rating) |
| 3 VO | Wiper of 10 kΩ contrast potentiometer between 5 V and GND |
| 4 RS | Arduino D12 |
| 5 R/W | GND |
| 6 E | Arduino D11 |
| 11 D4 | Arduino D5 |
| 12 D5 | Arduino D4 |
| 13 D6 | Arduino D3 |
| 14 D7 | Arduino D2 |
| 15 A / 16 K | Backlight supply and ground, with current limiting as required by module |

LCD D0–D3 are unused. The source sketch included PWM on Arduino D6, but its exact physical purpose is not specified; it is retained as an optional output, not required for the recommended potentiometer wiring. Leave D6 disconnected unless you know how the original control circuit was wired. Do not connect an LED backlight directly to a GPIO without verifying its current requirements. USB handles serial communication between the host and Uno; avoid driving Uno pins D0/D1 from another device during USB serial use.

## Validation procedure

1. Open the sketch in Arduino IDE with the LiquidCrystal library installed.
2. Select Arduino Uno and its USB port, compile and upload.
3. Open Serial Monitor: 9600 baud, Newline or Both NL & CR.
4. Send `Hi there!`; expect the status row to remain `UART Ready` and the second row to show the message.
5. Send `OK`; the second row should clear old characters. Send an empty line to clear it entirely. Send more than 16 printable characters; only the first 16 should display.
6. For electrical measurements, use a suitable logic analyzer or oscilloscope; 8N1 at 9600 baud should have roughly 104 us bit duration. Host timestamps include software/USB latency.

These are expected outcomes for the updated sketch, not a record of new physical tests.
