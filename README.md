# 32-bit MIPS Pipeline Processor

Junpeng She's five-stage processor project (July 2022) covered a 32-bit MIPS datapath, hazard handling, and FPGA validation with Vivado. This repository preserves the original design report and the Verilog printed in it. A portable core based on that design can be built and exercised with Icarus Verilog.

| Path | Contents |
| --- | --- |
| [Design report (Chinese PDF)](docs/design-report-zh.pdf) | Original report, including the pipeline diagrams, implementation notes, Vivado outputs and a hardware demonstration. Contact details were removed for public release. |
| [reference/](reference/) | Original pipeline registers and hazard logic transcribed from the report. The original top-level board project is unavailable. |
| [rtl/mips_core.v](rtl/mips_core.v) | Standalone version of the processor with separate instruction and data interfaces. |
| [sim/tb_mips_core.v](sim/tb_mips_core.v) | Self-checking test program and a small memory model. |

## Design

The five stages are instruction fetch (IF), decode (ID), execute (EX), memory (MEM), and write-back (WB). EX/MEM and MEM/WB results forward to the execute stage; WB also bypasses to decode. A load-use dependency holds the program counter and fetch/decode register for one cycle. Branches and jumps redirect in EX and flush younger instructions.

The portable RTL implements a teaching subset: register and immediate arithmetic and logic, shifts, signed and unsigned comparisons, `lui`, `lw`, `lb`, `sw`, `beq`, `bne`, `j`, `jal`, and `jr`. It uses little-endian bytes and asynchronous read interfaces in the simulation memory. Word accesses are aligned. Control transfers have no delay slot, and `jal` links to PC + 4. Exceptions and board-specific I/O are outside the standalone core.

## Run the simulation

With Icarus Verilog and Make installed:

```sh
make test
```

The test checks ALU and store forwarding, the two planned load-use stalls, correct handling of wrong-path stores, byte-load sign extension, jumps and the zero register.

The original Vivado timing report records a 14.5 ns constraint and +0.412 ns slack, equivalent to an estimated minimum period of 14.088 ns (about 70.9 MHz). This timing refers to the archived FPGA build. The portable version was verified by functional simulation.
