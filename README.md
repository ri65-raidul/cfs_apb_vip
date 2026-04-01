# cfs_apb_vip

A UVM-based Verification IP (VIP) for the AMBA APB (Advanced Peripheral Bus) protocol. Provides reusable stimulus generation and passive monitoring for verifying APB slave devices.

## Overview

This VIP implements the APB protocol's two-phase handshake (Setup + Access) and integrates with UVM testbenches. It supports configurable data and address widths, active/passive agent modes, and layered sequences for directed and randomized testing.

**Default configuration:** 32-bit data, 16-bit address.

## Repository Structure

```
cfs_apb_vip/
├── cfs_apb_vip/                  # VIP source files
│   ├── cfs_apb_pkg.sv            # Top-level package (import this)
│   ├── cfs_apb_if.sv             # APB interface definition
│   ├── cfs_apb_types.sv          # Enumerations and type aliases
│   ├── cfs_apb_item_base.sv      # Base transaction item
│   ├── cfs_apb_item_drv.sv       # Driver transaction item (adds timing control)
│   ├── cfs_apb_item_mon.sv       # Monitor transaction item (adds response fields)
│   ├── cfs_apb_agent_config.sv   # Agent configuration class
│   ├── cfs_apb_sequencer.sv      # UVM sequencer
│   ├── cfs_apb_driver.sv         # APB protocol driver
│   ├── cfs_apb_monitor.sv        # APB bus monitor
│   ├── cfs_apb_agent.sv          # Agent (encapsulates driver/monitor/sequencer)
│   ├── cfs_apb_sequence_base.sv  # Base sequence class
│   ├── cfs_apb_sequence_simple.sv   # Single random transaction
│   ├── cfs_apb_sequence_rw.sv       # Read-then-write pair
│   └── cfs_apb_sequence_random.sv   # Multiple random transactions
└── tb/                           # Example testbench
    ├── testbench.sv              # Top-level module (clock, reset, DUT)
    ├── cfs_algn_pkg.sv           # Environment package
    ├── cfs_algn_env.sv           # UVM environment
    ├── cfs_algn_test_pkg.sv      # Test package
    ├── cfs_algn_test_base.sv     # Base test class
    └── cfs_alg_test_reg_access.sv   # Register access test
```

## APB Protocol Implementation

Each transaction follows the standard APB two-phase protocol:

**Write:**
```
Cycle 1 (Setup):   psel=1, penable=0, pwrite=1, paddr=<addr>, pwdata=<data>
Cycle 2+ (Access): penable=1 — held until pready=1
Done:              psel=0, penable=0
```

**Read:**
```
Cycle 1 (Setup):   psel=1, penable=0, pwrite=0, paddr=<addr>
Cycle 2+ (Access): penable=1 — held until pready=1
Done:              prdata captured, psel=0, penable=0
```

Wait states (variable `pready` assertion) are fully supported.

## Interface Signals

| Signal       | Direction       | Description                         |
|--------------|-----------------|-------------------------------------|
| `pclk`       | input           | Clock                               |
| `preset_n`   | input           | Active-low reset                    |
| `paddr`      | master → slave  | Address bus (default 16-bit)        |
| `pwrite`     | master → slave  | Direction: 1=WRITE, 0=READ          |
| `psel`       | master → slave  | Slave select                        |
| `penable`    | master → slave  | Access phase enable                 |
| `pwdata`     | master → slave  | Write data (default 32-bit)         |
| `pready`     | slave → master  | Slave ready (wait state control)    |
| `prdata`     | slave → master  | Read data (default 32-bit)          |
| `pslverr`    | slave → master  | Error response (0=OKAY, 1=ERROR)    |

Override widths at compile time:
```
+define+CFS_APB_MAX_DATA_WIDTH=64
+define+CFS_APB_MAX_ADDR_WIDTH=32
```

## UVM Architecture

<img src="docs/testbench_diagram.jpg" alt="Testbench Block Diagram" width="400">

```
uvm_test
  └── cfs_algn_env (uvm_env)
        └── cfs_apb_agent
              ├── cfs_apb_agent_config   (vif, active/passive mode)
              ├── cfs_apb_monitor        (always present) → analysis_port
              ├── cfs_apb_sequencer      (UVM_ACTIVE only)
              └── cfs_apb_driver         (UVM_ACTIVE only)
```

The monitor publishes `cfs_apb_item_mon` objects on its `output_port` for connection to scoreboards or coverage collectors.

## Sequences

| Sequence                    | Description                                          |
|-----------------------------|------------------------------------------------------|
| `cfs_apb_sequence_simple`   | One fully randomized transaction                     |
| `cfs_apb_sequence_rw`       | READ followed by WRITE to the same address           |
| `cfs_apb_sequence_random`   | 1–10 back-to-back simple sequences                   |

All sequences extend `cfs_apb_sequence_base` and are parameterized with `cfs_apb_item_drv`. Driver items expose soft constraints on `pre_drive_delay` and `post_drive_delay` (≤5 cycles each) that can be overridden in derived sequences.

## Integration Guide

### 1. Compile the VIP

Compile `cfs_apb_vip/cfs_apb_pkg.sv` before your testbench files. The package includes the interface and all VIP classes in dependency order.

### 2. Instantiate the interface in your top module

```systemverilog
cfs_apb_if apb_if(.pclk(clk), .preset_n(rst_n));
```

### 3. Register the virtual interface

```systemverilog
uvm_config_db #(cfs_apb_vif)::set(null, "uvm_test_top.*", "vif", apb_if);
```

### 4. Instantiate the agent in your environment

```systemverilog
class my_env extends uvm_env;
  cfs_apb_agent apb_agent;

  function void build_phase(uvm_phase phase);
    apb_agent = cfs_apb_agent::type_id::create("apb_agent", this);
  endfunction
endclass
```

### 5. Run a sequence in your test

```systemverilog
cfs_apb_sequence_rw rw_seq = cfs_apb_sequence_rw::type_id::create("rw_seq");
rw_seq.start(env.apb_agent.sequencer);
```

## Example Test

`cfs_alg_test_reg_access` demonstrates parallel sequence execution:

```systemverilog
// Fork three sequences simultaneously
fork
  begin  // Simple write: 0x11 → address 0x0
    simple_seq.start(env.apb_agent.sequencer);
  end
  begin  // Read-write pair at address 0xC
    rw_seq.start(env.apb_agent.sequencer);
  end
  begin  // 3 random transactions
    rand_seq.start(env.apb_agent.sequencer);
  end
join
```

## Transaction Types

**`cfs_apb_item_drv`** — used by sequences/driver:
- `dir` — `CFS_APB_READ` or `CFS_APB_WRITE`
- `addr` — target address
- `data` — write data (ignored on reads)
- `pre_drive_delay` — idle cycles before transaction
- `post_drive_delay` — idle cycles after transaction

**`cfs_apb_item_mon`** — published by monitor:
- `dir`, `addr`, `data` — captured transaction fields
- `response` — `CFS_APB_OKAY` or `CFS_APB_ERR`
- `length` — transaction duration in clock cycles
- `prev_item_delay` — idle cycles since previous transaction
