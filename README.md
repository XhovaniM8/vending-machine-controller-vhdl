# Vending Machine Controller (VHDL)

A finite-state-machine (FSM) vending machine controller written in VHDL, designed and
simulated in Xilinx ISE Design Suite 14.7 and implemented on a Digilent Nexys 3
(Xilinx Spartan-6) FPGA trainer board.

This was originally a lab project for **EET 316** at Farmingdale State College
(Professor Radu), written by Xhovani Mali, December 2020. The lab report has been
transcribed into this repository along with the original VHDL source, testbench, and
pin constraints.

## Overview

The controller accepts nickels, dimes, and quarters (one coin per clock edge, via
three single-bit inputs) and tracks the running total in 5-cent increments. Candy
costs **25 cents**. Once the inserted total reaches or exceeds 25 cents, the FSM
dispenses the candy and, if the customer overpaid, returns change using the same
nickel/dime output lines used for coin change.

Because change is only ever signaled as a single pulse on `nickel_out` / `dime_out`
per state, amounts larger than one coin's worth of change (15¢ and 20¢) are paid out
over **two consecutive states** — e.g. 15¢ change is a nickel pulse followed by a dime
pulse as the FSM passes through an intermediate state on its way back to idle. See the
state table below.

A clock divider is included so the FSM can be driven from the Nexys 3's onboard
100 MHz oscillator instead of requiring an external slow clock.

## Repository layout

```
src/          vm_fsm.vhd          -- FSM + clock divider (the design)
sim/          vm_fsm_tb.vhd       -- self-checking-free testbench / stimulus
constraints/  vm_fsm.ucf          -- Nexys 3 pin constraints (ISE .ucf format)
docs/         state_diagram.png   -- FSM state diagram (Appendix 1 of the lab report)
              lab_report.pdf      -- original scanned lab report (objective, equipment,
                                     conclusion, full listings, waveform)
```

## Objective (from the original lab)

- Design the vending machine controller using an FSM state diagram.
- Simulate the controller for functional verification.
- Implement the controller on the Nexys 3 platform, using a 1 Hz-derived clock
  (from the onboard clock divider) to drive the controller.

## Equipment used

| Item | Description       | Manufacturer | Model / Product Name   |
|------|--------------------|--------------|-------------------------|
| 1    | FPGA Trainer Board | Digilent     | Nexys 3                 |
| 2    | Software           | Xilinx       | ISE Design Suite 14.7   |
| 3    | Software           | Digilent     | Adept Suite             |

## Ports

| Port         | Direction | Description                                  |
|--------------|-----------|-----------------------------------------------|
| `reset`      | in        | Asynchronous reset, returns FSM to idle (`s0`) |
| `clk`        | in        | 100 MHz board clock                            |
| `nickel_in`  | in        | Nickel inserted (pulse)                        |
| `dime_in`    | in        | Dime inserted (pulse)                          |
| `quarter_in` | in        | Quarter inserted (pulse)                       |
| `cout`       | out       | Divided clock output (drives the FSM)          |
| `nickel_out` | out       | Nickel returned as change                      |
| `dime_out`   | out       | Dime returned as change                        |
| `candy_out`  | out       | Candy dispensed                                |

## FSM design

The controller has 10 states: five "accumulate" states tracking totals of 0, 5, 10,
15, and 20 cents (`s0`, `s5`, `s10`, `s15`, `s20`), and five "dispense" states
(`s25`, `s30`, `s35`, `s40`, `s45`) reached once the total hits or exceeds 25 cents.

![FSM state diagram](docs/state_diagram.png)

| State | Total inserted | +nickel → | +dime → | +quarter →        | Outputs this state          |
|-------|-----------------|-----------|---------|--------------------|------------------------------|
| s0    | 0¢              | s5        | s10     | s25                | —                            |
| s5    | 5¢              | s10       | s15     | s30                | —                            |
| s10   | 10¢             | s15       | s20     | s35                | —                            |
| s15   | 15¢             | s20       | s25     | s40                | —                            |
| s20   | 20¢             | s25       | s30     | s45                | —                            |
| s25   | 25¢ (exact)     | → s0      |         |                    | `candy_out=1`                |
| s30   | 30¢ (+5¢ over)  | → s0      |         |                    | `candy_out=1`, `nickel_out=1`|
| s35   | 35¢ (+10¢ over) | → s0      |         |                    | `candy_out=1`, `dime_out=1`  |
| s40   | 40¢ (+15¢ over) | → s35     |         |                    | `candy_out=1`, `nickel_out=1`|
| s45   | 45¢ (+20¢ over) | → s35     |         |                    | `candy_out=1`, `dime_out=1`  |

`s40` and `s45` route back through `s35` instead of straight to `s0` so that the full
15¢ (nickel + dime) or 20¢ (dime + dime) of change is paid out as two separate coin
pulses across two clock cycles, since each state can only assert one change output.

Any unreached state (`when others`) falls back to `s0`.

## Clock divider

`vm_fsm.vhd` includes a 4-stage ripple counter (`count0`..`count3`) that divides the
input `clk` down before toggling an internal signal `D`, which is used both as the FSM
"clock" (via a `D'event and D = '1'` check) and as the `cout` output driving an LED.

```vhdl
constant TIMECONST : integer := 10; -- set to 87 for ~1-2 Hz on real hardware
```

- **In simulation**, `TIMECONST = 10` divides the clock down to roughly 9.09 kHz,
  which is fast enough to simulate in a reasonable amount of time (a true 1 Hz divide
  is extremely slow to simulate).
- **On real hardware**, set `TIMECONST` back to `87` to get the controller running at
  roughly 1–2 Hz, matching the lab objective of driving the FSM from a divided 1 Hz
  clock.

## Simulating

The testbench in `sim/vm_fsm_tb.vhd` instantiates the UUT, generates a 10 ns-period
clock, pulses `reset`, and then walks through a sequence of coin insertions
(nickel + quarter, then several dimes, then a final quarter) to exercise change
dispensing on multiple paths through the FSM.

With [GHDL](https://ghdl.github.io/ghdl/) + GTKWave:

```sh
ghdl -a src/vm_fsm.vhd
ghdl -a sim/vm_fsm_tb.vhd
ghdl -e vm_fsm_tb
ghdl -r vm_fsm_tb --wave=vm_fsm_tb.ghw
gtkwave vm_fsm_tb.ghw
```

Or in Xilinx ISE: add `src/vm_fsm.vhd` and `sim/vm_fsm_tb.vhd` to a project, set
`vm_fsm_tb` as the simulation top module, and run the ISim behavioral simulation.

> Note from the original lab: on older versions of ISE, if synthesis complains that it
> "cannot read the `out`" for the divided-clock signal being fed back into the FSM
> process, route it through an internal signal instead of driving the FSM directly
> from a `buffer`/`out` port.

## Implementing on the Nexys 3

1. Create a new ISE project targeting the Nexys 3 (Spartan-6 XC6SLX16-CSG324).
2. Add `src/vm_fsm.vhd` as the top-level source.
3. Add `constraints/vm_fsm.ucf` for pin locations.
4. Set `TIMECONST` to `87` in `vm_fsm.vhd` for a ~1–2 Hz divided clock.
5. Generate the bitstream and program the board with Digilent Adept.

### Pin constraints (Nexys 3)

| Signal       | Pin  | Board connection            |
|--------------|------|------------------------------|
| `clk`        | V10  | 100 MHz onboard clock         |
| `reset`      | T10  | Switch 0 (asynchronous reset) |
| `nickel_in`  | T9   | Switch                        |
| `dime_in`    | V9   | Switch                        |
| `quarter_in` | M8   | Switch                        |
| `cout`       | U16  | LD0 (divided clock indicator) |
| `nickel_out` | V16  | LD1                            |
| `dime_out`   | U15  | LD2                            |
| `candy_out`  | H11  | LD5                            |

## License

Educational project, provided as-is for reference.
