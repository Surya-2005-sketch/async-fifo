# Parameterized Asynchronous FIFO

A parameterized Asynchronous FIFO designed in SystemVerilog for reliable data transfer between two independent clock domains.

## Project Overview

This project implements an asynchronous FIFO using Gray-code pointer synchronization and two-stage clock-domain-crossing synchronizers.

The design supports independent write and read clocks and provides full and empty status flags.

## Specifications

| Parameter | Value |
|---|---|
| HDL | SystemVerilog |
| FIFO Depth | 16 |
| Data Width | 8 bits |
| Write Clock | 100 MHz |
| Read Clock | Asynchronous |
| CDC Technique | Gray-code pointers + 2-stage synchronizers |
| Technology | SKY130 HD |
| Synthesis | Yosys |
| Timing Analysis | OpenSTA |
| Simulation | Icarus Verilog |

## Architecture

The FIFO consists of:

- Write pointer
- Read pointer
- Gray-code conversion
- Write-to-read clock-domain synchronizer
- Read-to-write clock-domain synchronizer
- FIFO memory
- Full detection logic
- Empty detection logic

Architecture diagram:

`docs/async_fifo_architecture.drawio`

## Clock Domain Crossing

The write and read domains operate independently.

Binary pointers are converted to Gray code before crossing clock domains. Two-stage synchronizers are used to safely transfer the Gray-coded pointers between the clock domains.

This reduces the risk of metastability during clock-domain crossing.

## Verification

The design was verified using multiple SystemVerilog testbenches covering:

- Gray-code counter
- Write pointer
- Read pointer
- FIFO memory
- FIFO status
- Synchronizer
- Gray-code transitions
- CDC latency
- FIFO full/wraparound
- Randomized FIFO operation
- Complete asynchronous FIFO operation

### Functional Verification Result

- Total Writes: 8
- Total Reads: 8
- Errors: 0
- Status: **PASS**

## Synthesis

RTL synthesis was performed using Yosys.

The synthesized design was mapped to the SKY130 HD standard-cell library.

### RTL Synthesis Statistics

- Number of cells before technology mapping: 119
- Technology-mapped standard cells generated successfully

## Static Timing Analysis

Static timing analysis was performed using OpenSTA.

### Timing Results

| Timing Metric | Result |
|---|---:|
| Worst Setup Slack | +5.66 ns |
| Worst Hold Slack | +0.14 ns |
| Timing Violations | None |

Both setup and hold timing requirements were met under the applied constraints.

## Timing Constraints

The design uses:

- 10 ns write-clock period
- 10 ns read-clock period
- Asynchronous clock grouping
- Input delays
- Output delays
- 0.20 ns clock uncertainty

Constraint file:

`synthesis/async_fifo.sdc`

## Project Structure

```text
async-fifo/
├── rtl/
│   ├── async_fifo.sv
│   ├── fifo_memory.sv
│   ├── fifo_status.sv
│   ├── gray_counter.sv
│   ├── read_pointer.sv
│   ├── sync_r2w.sv
│   ├── sync_w2r.sv
│   └── write_pointer.sv
│
├── tb/
│   ├── async_fifo_tb.sv
│   ├── cdc_latency_tb.sv
│   ├── fifo_full_wrap_tb.sv
│   ├── fifo_memory_tb.sv
│   ├── fifo_status_tb.sv
│   ├── gray_counter_tb.sv
│   ├── gray_transition_tb.sv
│   ├── random_fifo_tb.sv
│   ├── read_pointer_tb.sv
│   ├── synchronizer_tb.sv
│   └── write_pointer_tb.sv
│
├── sim/
│   └── Simulation outputs and VCD waveforms
│
├── synthesis/
│   ├── async_fifo_netlist.v
│   ├── async_fifo.sdc
│   ├── async_fifo_sky130.v
│   ├── yosys_report.txt
│   ├── setup_paths.rpt
│   ├── hold_paths.rpt
│   └── timing_checks.rpt
│
└── docs/
    ├── architecture.txt
    ├── project_specs.txt
    └── async_fifo_architecture.drawio
