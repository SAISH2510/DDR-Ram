# Quad-Channel DDR RAM Design

## Overview

This project focuses on designing a Quad-Channel DDR-style RAM architecture using Verilog HDL. The design explores parallel memory channels, bank organization, dual-edge data transfers, memory addressing, and arbitration.

The architecture consists of four independent memory channels, with four banks per channel, providing a total of 16 memory banks.

Each channel uses a 64-bit memory data path, with DDR-style operation divided into two 32-bit transfers: one on the rising clock edge and another on the falling clock edge.

## Key Features

- Four independent memory channels.
- Four memory banks per channel.
- Shared logical address space with channel interleaving.
- 64-bit memory data width.
- 32-bit rising-edge and 32-bit falling-edge data paths.
- Independent bank controllers.
- Read and write FIFO architecture.
- Prefetch buffering.
- Round-robin arbitration.
- Modular RTL design using Verilog HDL.
- SystemVerilog-based functional verification planned.

## Architecture

The design is organized into the following components:

1. **Memory Mapper:** Divides the logical address space among four channels using address interleaving.
2. **Channel Interface:** Handles incoming read and write requests and manages request-response handshaking.
3. **Channel Controller:** Coordinates memory operations and manages the four banks within a channel.
4. **Bank Controller:** Handles bank activation, read, write, and precharge operations.
5. **Memory Array:** Provides 64-bit memory storage.
6. **FIFO:** Temporarily stores incoming and outgoing memory data.
7. **Prefetch Buffer:** Stores prefetched data for later access.
8. **DDR Interface:** Models data capture on both rising and falling clock edges.
9. **Bus Arbiter:** Implements round-robin arbitration.
10. **Command Controller:** Selects and forwards channel commands.

## Memory Organization

| Parameter | Configuration |
|---|---|
| Number of channels | 4 |
| Banks per channel | 4 |
| Total banks | 16 |
| Data width | 64 bits |
| Rising-edge transfer | 32 bits |
| Falling-edge transfer | 32 bits |
| Locations per bank | 4096 |
| Locations per channel | 16384 |
| Total memory capacity | 512 KiB |

### Address Mapping

The 16-bit logical address is divided into:

- Bits [1:0]: Channel selection.
- Bits [15:2]: Channel-local address.

The channel-local address is further divided into:

- Bits [1:0]: Bank selection.
- Bits [7:2]: Column address.
- Bits [13:8]: Row address.

This provides an interleaved logical address space across four channels.

## Project Structure

```text
QUAD_DDR_RAM/
│
├── rtl/
│   ├── top/
│   │   └── quad_ddr_top.v
│   │
│   ├── controller/
│   │   ├── bus_arbiter.v
│   │   └── command_controller.v
│   │
│   ├── memory/
│   │   ├── memory_mapper.v
│   │   ├── memory_array.v
│   │   └── bank_controller.v
│   │
│   ├── channels/
│   │   ├── channel_controller.v
│   │   └── channel_interface.v
│   │
│   ├── buffers/
│   │   ├── fifo.v
│   │   ├── read_fifo.v
│   │   ├── write_fifo.v
│   │   └── prefetch_buffer.v
│   │
│   └── ddr/
│       └── ddr_interface.v
│
├── verification/
│
├── constraints/
│
├── README.md
└── .gitignore
```

## Tools and Technologies

- Verilog HDL
- SystemVerilog
- Icarus Verilog
- GTKWave
- VS Code

## Compilation

The current host-to-memory path can be compiled using Icarus Verilog 12 or
newer. From the repository root in PowerShell:

```powershell
iverilog -g2012 -Wall -s quad_ddr_top -o quad_ram `
  rtl\memory\memory_mapper.v `
  rtl\memory\memory_array.v `
  rtl\memory\bank_controller.v `
  rtl\channel\channel_interface.v `
  rtl\channel\channel_controller.v `
  rtl\top\quad_ddr_top.v
```

This compiles the top-level RTL. A testbench is needed to generate simulation
stimulus before running the output with `vvp quad_ram`.


## Verification

SystemVerilog verification is planned after RTL integration.

The intended verification coverage includes:

- Reset operation.
- Read and write operations.
- Address mapping.
- Channel selection.
- Bank activation and precharge.
- Rising-edge and falling-edge data transfers.
- FIFO operations.
- Arbitration fairness.
- Simultaneous requests and resource conflicts.
- Data integrity and boundary conditions.

## Current Design Scope

This project currently implements a behavioural model of a quad-channel, banked, DDR-style RAM architecture.

It is intended as an RTL design and learning project. It is not a complete physical DDR SDRAM controller or PHY. Features such as DQS, calibration, training, and full JEDEC timing compliance are outside the current implementation scope.

Some existing modules, including the FIFOs, prefetch buffer, DDR interface, arbiter, and command controller, still require integration into the top-level data path.

## Future Improvements

- Complete integration of all RTL modules.
- Develop SystemVerilog testbenches.
- Verify concurrent channel operations.
- Improve bank scheduling and arbitration.
- Perform synthesis and area analysis.
- Perform static timing analysis.
- Explore FPGA implementation.

## Author

**Saish Sandeep Vernekar**

Electronics and Communication Engineering

## License

This project is intended for educational and research purposes.