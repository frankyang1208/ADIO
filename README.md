# Cyclone 10 LP FPGA Modular Fiber Optic I/O Platform

## Overview

This repository contains the FPGA development for a modular industrial fiber optic I/O system based on the Intel Cyclone 10 LP FPGA.

Each device combines a four-channel analog input or analog output baseboard with two switch-configurable 16-channel digital I/O boards. The FPGA firmware recognizes the selected hardware configuration and supports complementary device pairs communicating over a bit-synchronized 1×9 fiber optic link at up to 20 Mbps.

The design uses a self-developed serial communication protocol for data exchange between two FPGAs.

## System Highlights

| Feature | Specification |
| --- | --- |
| FPGA family | Intel Cyclone 10 LP |
| Hardware architecture | Three-board modular device |
| Analog I/O | 4-channel analog input or 4-channel analog output |
| Digital I/O | Two 16-channel switch-configurable boards |
| Supported digital configuration | 16 digital inputs + 16 digital outputs per device |
| Inter-FPGA communication | Custom serial protocol developed in-house |
| Optical interface | 1×9 fiber optic transceiver |
| Optical link mechanism | Bit-synchronized serial communication |
| Maximum optical serial link rate | Up to 20 Mbps |

## Modular Hardware Architecture

Each device contains three boards:

| Board | Function |
| --- | --- |
| Bottom board | Four-channel analog input or analog output circuitry, including an FPGA |
| Digital I/O board 1 | 16 digital channels, switch-selectable as inputs or outputs |
| Digital I/O board 2 | 16 digital channels, switch-selectable as inputs or outputs |

```text
         +----------------------------------------------+
         | Digital I/O Board 2                         |
         | 16 Channels: DI or DO (Switch Selectable)    |
         +----------------------------------------------+
                             |
         +----------------------------------------------+
         | Digital I/O Board 1                         |
         | 16 Channels: DI or DO (Switch Selectable)    |
         +----------------------------------------------+
                             |
         +----------------------------------------------+
         | Analog Input / Output Baseboard             |
         | 4 Channels + Cyclone 10 LP FPGA              |
         +----------------------------------------------+

              Logical inter-FPGA communication:

              FPGA A <-- Custom Serial --> FPGA B
                         Protocol
```

The board stack and logical FPGA link are illustrated separately. The exact location of the second FPGA and the internal board-to-board wiring are not specified here.

## Device Configuration

The digital boards are configured using hardware switches. The FPGA firmware recognizes the selected configuration and handles the corresponding I/O functions.

The following two complementary configurations are supported:

| Configuration | Analog Baseboard | Digital Board 1 | Digital Board 2 |
| --- | --- | --- | --- |
| Device A — Analog Input | 4 analog inputs | 16 digital inputs | 16 digital outputs |
| Device B — Analog Output | 4 analog outputs | 16 digital outputs | 16 digital inputs |

Each configured device therefore contains four analog channels and 32 digital channels, including 16 digital inputs and 16 digital outputs.

## Paired Device Communication

Two complementary devices communicate through their 1×9 fiber optic ports.

```text
+-----------------------------+     +-----------------------------+
| Device A                    |     | Device B                    |
|                             |     |                             |
| 4 Analog Inputs             |---->| 4 Analog Outputs            |
| 16 Digital Inputs           |---->| 16 Digital Outputs          |
| 16 Digital Outputs          |<----| 16 Digital Inputs           |
|                             |     |                             |
| FPGA + 1x9 Optical Port     |     | FPGA + 1x9 Optical Port     |
+-------------+---------------+     +-------------+---------------+
              |                                   |
              +====== Optical Fiber Link =========+
                Bit Synchronization / Up to 20 Mbps
```

The arrows represent logical signal directions. All three signal groups are transported over the optical link; the diagram does not imply dedicated physical links for each signal group.

### Signal Mapping

- Four analog input channels on Device A correspond to four analog output channels on Device B.
- Sixteen digital inputs on Device A correspond to sixteen digital outputs on Device B.
- Sixteen digital inputs on Device B correspond to sixteen digital outputs on Device A.

This arrangement supports one-way analog signal transport and bidirectional digital signal transport between paired devices.

## Custom Inter-FPGA Serial Communication

A proprietary, self-designed serial protocol is used for communication between the two FPGAs within the modular system.

The FPGA development encompasses the custom serial data exchange, product configuration handling, and coordination of analog and digital I/O channels.

The internal FPGA-to-FPGA interface is distinct from the external fiber optic link. Its exact frame format, timing parameters, and error-handling mechanism are implementation-specific.

## Bit-Synchronized Optical Communication

The external device-to-device communication uses a 1×9 optical transceiver rather than assuming an Ethernet-based link.

The optical data stream uses bit synchronization and supports a serial link rate of up to 20 Mbps. Bit synchronization enables the receiving logic to align its sampling with the incoming serial stream.

The stated link rate is the maximum serial bit rate, not a guaranteed application payload throughput. Optical module specifications, line encoding, synchronization logic, and frame overhead determine implementation-specific performance.

## FPGA Engineering Scope

- Cyclone 10 LP FPGA development for modular industrial I/O.
- Multi-channel analog input/output integration.
- Switch-based selection of digital input and output boards.
- Configuration-aware FPGA firmware.
- Custom FPGA-to-FPGA serial protocol implementation.
- Optical serial communication using 1×9 transceivers.
- Receiver bit synchronization and serial data handling.
- Paired-device channel mapping and hardware/FPGA integration.

## Repository Structure

The repository contains development variants and historical FPGA project snapshots. Selected directories on the `main` branch are listed below using their original names:

| Directory | Source folder |
| --- | --- |
| Development baseline | [Dev](Dev/) |
| Development snapshot | [Dev_2025_11_24_GOOD](Dev_2025_11_24_GOOD/) |
| Four-channel analog multiplexing variant | [Dev_420_4Ch_Mux_2025_11_24](Dev_420_4Ch_Mux_2025_11_24/) |
| Analog multiplexing / UART variant | [Dev_420_4Ch_Mux_UART](Dev_420_4Ch_Mux_UART/) |
| I/O development snapshot | [Dev_420_IO_MAX_2025_11_24](Dev_420_IO_MAX_2025_11_24/) |
| I/O development snapshot | [Dev_420_IO_MAX_2025_11_6](Dev_420_IO_MAX_2025_11_6/) |
| I/O / UART variant | [Dev_420_IO_MAX_UART](Dev_420_IO_MAX_UART/) |
| DAC mainboard development | [Dev_DAC_MB](Dev_DAC_MB/) |
| Verification-labeled snapshot | [Dev_GOOD_AFTER_VERIFICATION](Dev_GOOD_AFTER_VERIFICATION/) |
| Historical project snapshot | [2025_10_28_Version_Good_Only_Quartuss_11](2025_10_28_Version_Good_Only_Quartuss_11/) |
| Historical project snapshot | [2025_11_14](2025_11_14/) |

The folder descriptions are based on the directory names and do not establish release status, FPGA programming compatibility, or test results. Use the appropriate Quartus project, FPGA part selection, pin assignments, timing constraints, and build configuration for the intended hardware revision.

## Intended Applications

- Industrial remote I/O and signal extension
- Analog signal transmission over optical fiber
- Bidirectional digital control and status monitoring
- Modular industrial automation equipment
- FPGA-based custom serial optical communication systems

## Source Repository

[Cyclone10LP-FPGA-Modular-Fiber-IO](https://github.com/frankyang1208/Cyclone10LP-FPGA-Modular-Fiber-IO)
