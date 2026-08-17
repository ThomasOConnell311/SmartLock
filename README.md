# FPGA–ESP32 Smart Lock

A smart lock system built around a **Basys 3 FPGA** and **ESP32**, combining FPGA-based access control with microcontroller-based communication. The current system supports keypad PIN authentication, bidirectional UART communication, and servo-based lock control.

The project is being developed as a modular hardware/software system, with future plans for facial recognition and application-based control.

## Current Features

- 4x4 matrix keypad PIN entry
- FPGA-based PIN verification
- Servo lock/unlock control using PWM
- Bidirectional UART communication between the Basys 3 and ESP32
- ESP32 command interface
- Automatic relocking after a configurable timeout
- Access granted/denied handling
- Lock status reporting
- FPGA finite-state-machine-based access control

The current default keypad PIN is:

```text
1234
```

## System Architecture

```text
                     +------------------+
                     |      ESP32       |
                     |                  |
                     | UART Interface   |
                     +--------+---------+
                              |
                         UART TX/RX
                              |
                     +--------v---------+
                     |   Basys 3 FPGA   |
                     |                  |
                     |  UART Receiver   |
                     |  Command Parser  |
                     |  Access FSM      |
                     |  PIN Checker     |
                     |  Keypad Scanner  |
                     |  Servo PWM       |
                     +----+--------+----+
                          |        |
                       Keypad    Servo
                          |        |
                          |        v
                          |     Lock/Unlock
                          |
                       PIN Entry
```

The FPGA performs the primary access-control logic, while the ESP32 provides an external communication interface.

## FPGA Design

The FPGA portion is written in **SystemVerilog** and implemented on a **Digilent Basys 3** using AMD Vivado.

### `top_smart_lock.sv`

Top-level module that integrates the UART interface, keypad, PIN verification, access-control FSM, and servo controller.

### `uart_rx.sv`

UART receiver used to receive serial data from the ESP32.

### `uart_tx.sv`

Low-level UART transmitter used for transmitting individual bytes.

### `uart_tx_string.sv`

Controls transmission of complete FPGA status messages to the ESP32.

### `command_parser.sv`

Interprets commands received from the ESP32 and generates control signals for the access FSM.

### `access_fsm.sv`

Finite state machine responsible for the overall lock state and access decisions.

It handles:

- Lock requests
- Unlock requests
- Valid PIN authentication
- Invalid PIN authentication
- External authentication commands
- Automatic relocking
- Status responses

### `keypad.sv`

Scans the 4x4 matrix keypad by sequentially driving its columns and reading its rows.

The module decodes keypad presses and generates synchronized key events for the PIN verification logic.

### `pin_check.sv`

Collects keypad digits and compares the entered four-digit PIN against the stored PIN.

The `*` key clears the current PIN entry.

### `servo_pwm.sv`

Generates the PWM waveform required to control the lock servo.

The current design uses approximately:

```text
Locked position:   1 ms pulse
Unlocked position: 2 ms pulse
PWM period:        20 ms
```

## ESP32 Firmware

The ESP32 firmware is written in **C using ESP-IDF**.

The ESP32 communicates with the FPGA over UART and provides an interface through which external software can issue commands and receive lock status information.

The communication architecture separates higher-level communication tasks from the FPGA's access-control logic.

## FPGA–ESP32 Communication

The Basys 3 and ESP32 communicate using a bidirectional UART connection at:

```text
115200 baud
```

The FPGA can receive commands for operations such as:

- Lock
- Unlock
- Request status
- External authentication success
- External authentication failure

The FPGA can return responses indicating states such as:

```text
GRANTED
DENIED
LOCKED
UNLOCKED
ERROR
```

## Hardware

Current hardware includes:

- Digilent Basys 3 FPGA development board
- ESP32 development board
- 4x4 matrix keypad
- Servo motor
- External 5 V servo power supply
- Breadboard and jumper wires

The FPGA and ESP32 use 3.3 V logic for UART communication and share a common ground.

The servo is controlled by the FPGA but powered separately to avoid drawing servo current from the FPGA I/O.

## Repository Structure

```text
.
├── fpga/
│   ├── rtl/
│   │   ├── access_fsm.sv
│   │   ├── command_parser.sv
│   │   ├── debounce.sv
│   │   ├── edge_detect.sv
│   │   ├── keypad.sv
│   │   ├── pin_check.sv
│   │   ├── servo_pwm.sv
│   │   ├── top_smart_lock.sv
│   │   ├── uart_rx.sv
│   │   ├── uart_tx.sv
│   │   └── uart_tx_string.sv
│   │
│   └── constraints/
│       └── smart_lock_constraints.xdc
│
├── esp32/
│   ├── CMakeLists.txt
│   └── main/
│       ├── CMakeLists.txt
│       └── main.c
│
└── README.md
```

## Development and Debugging

The system was developed incrementally by testing individual modules before integrating them into the complete design.

Hardware debugging was performed using the Basys 3 LEDs to expose internal signals such as decoded keypad values, keypad state, PIN digit count, UART events, and access-control states.

One integration issue involved synchronizing keypad detection with PIN verification. Although keypad values were decoded correctly, the PIN checker initially processed key events before the decoded value was reliably synchronized. The keypad interface was modified to latch the decoded key value and generate a synchronized valid event before the PIN checker processes the digit.

## Verification

The FPGA design has been tested through physical hardware operation on the Basys 3.

SystemVerilog testbenches for individual modules and top-level integration are planned to provide additional simulation-based verification.

## Current Project Status

Currently working:

- [x] FPGA UART receiver/transmitter
- [x] ESP32–FPGA bidirectional UART communication
- [x] UART command parsing
- [x] Access-control FSM
- [x] 4x4 keypad scanning
- [x] Four-digit PIN authentication
- [x] Servo PWM generation
- [x] Servo lock/unlock control
- [x] Automatic relocking
- [x] FPGA status responses

In development / planned:

- [ ] Physical lock and servo linkage
- [ ] SystemVerilog verification testbenches
- [ ] Facial recognition integration
- [ ] Application interface
- [ ] User-configurable PIN storage
- [ ] Final enclosure and standalone hardware integration

## Planned Facial Recognition Integration

Facial recognition is **not currently implemented** in the completed system.

The architecture has been designed to support it in a future revision. A facial-recognition application will communicate its authentication result to the ESP32, which will forward the result to the FPGA through the existing UART protocol.

This allows facial recognition to be added without replacing the FPGA access-control architecture.

## Tools and Technologies

- SystemVerilog
- AMD Vivado
- Digilent Basys 3
- Xilinx Artix-7 FPGA
- ESP32
- ESP-IDF
- C
- UART
- PWM
- Finite State Machines