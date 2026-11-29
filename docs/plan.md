# Digital Security System (Xilinx Basys 3, Verilog)

## Overview

4-digit passcode security system on the Basys 3 board. FSM-based, with admin
reprogramming of the master key and a 30-second lockout after 3 failed attempts.
The design runs from the 100 MHz board clock, divided down to 1 Hz (lockout
timer) and 500 Hz (display multiplexing) by counters, with no PLL.

## File Structure

```
COMPE-470-L-Final-Project/
├── README.md
├── constraints/
│   └── basys3.xdc
├── docs/
│   ├── plan.md
│   └── Final Project Description for Approval - Son Huynh-1.pdf
├── sim/
│   ├── tb_admin_module.v
│   ├── tb_code_input.v
│   ├── tb_comparator.v
│   └── tb_security_fsm.v
└── src/
    ├── admin_module.v
    ├── clk_divider.v
    ├── code_input.v
    ├── comparator.v
    ├── debounce.v
    ├── display_controller.v
    ├── security_fsm.v
    ├── seven_seg_decoder.v
    ├── timer_module.v
    └── top_module.v
```

## Pin Assignments

| Signal           | FPGA Pin | Function                          |
|------------------|----------|-----------------------------------|
| `clk`            | W5       | 100 MHz system clock              |
| `btnC`           | U18      | Enter current digit               |
| `btnR`           | T17      | Submit full 4-digit code          |
| `btnL`           | W19      | Clear entry / global reset        |
| `sw_digit[3:0]`  | V17–W17  | Digit value input (0–15, clamp 9) |
| `admin_sw`       | R2       | Admin mode enable (SW15)          |
| `led[0]`         | U16      | Ready / entering indicator        |
| `led[1]`         | E19      | Unlocked indicator                |
| `led[2]`         | U19      | Locked-out indicator              |
| `led[3]`         | V19      | Admin mode active                 |
| `led[15:4]`      | misc     | Flash on wrong entry              |
| `seg[6:0]`       | W7–U7    | 7-segment cathodes (active-low)   |
| `an[3:0]`        | U2–W4    | Digit anodes (active-low)         |
| `dp`             | V7       | Decimal point (held off)          |

## Modules

### clk_divider.v
- In: `clk` (100 MHz), `rst`
- Out: `clk_1hz`, `clk_500hz`
- Counter-based dividers, no PLL

### debounce.v
- In: `clk`, `rst`, `btn_raw`
- Out: `btn_clean` (single-cycle pulse)
- 2-FF synchronizer plus a stability counter, with rising-edge detection

### security_fsm.v
States (one-hot):
- `IDLE 4'b0001` waiting; display `----`
- `ENTERING 4'b0010` collecting digits
- `UNLOCKED 4'b0100` correct code; display `OPEN`; `led[1]` on
- `LOCKED_OUT 4'b1000` 3 failures; display `Err`; 30-second timer

Transitions:
- IDLE to ENTERING on first BTNC (when not in admin mode)
- ENTERING to UNLOCKED on BTNR with match
- ENTERING to IDLE on BTNR with mismatch while `fail_count` < 2; `fail_count` increments
- ENTERING to LOCKED_OUT on BTNR with mismatch when `fail_count` == 2
- LOCKED_OUT to IDLE on `timer_done`; `fail_count` reset
- IDLE, ENTERING or UNLOCKED to IDLE on BTNL; `fail_count` is kept and LOCKED_OUT is not cleared

### code_input.v
- In: `clk`, `rst`, `clear`, `btn_enter`, `sw_digit[3:0]`
- Out: `entered_code[15:0]`, `digits_full`, `digit_index[1:0]`
- Clamps `sw_digit` greater than 9 to 9
- Clears on `rst` or `clear`

### comparator.v
- In: `entered_code[15:0]`, `master_key[15:0]`, `btn_submit`, `digits_full`
- Out: `match`, `mismatch`
- Combinational equality; outputs valid only when `btn_submit` and `digits_full` are asserted

### admin_module.v
- In: `clk`, `rst`, `admin_sw`, `btn_enter`, `btn_submit`, `sw_digit[3:0]`, `state[3:0]`
- Out: `master_key[15:0]`
- Active only when `admin_sw` is 1 and `state` is UNLOCKED
- Same digit-entry flow as normal user; clamps digits greater than 9 to 9
- Default master key: `16'h1234`

### timer_module.v
- In: `clk_1hz`, `rst`, `start`
- Out: `done`
- Counts 30 of the 1 Hz ticks; resets when `start` goes low

### display_controller.v
- In: `clk_500hz`, `rst`, `state[3:0]`, `admin_mode`, `entered_code[15:0]`, `brief_pos[1:0]`, `brief_active`
- Out: `seg[6:0]`, `an[3:0]`
- IDLE shows `----`; ENTERING shows the just-entered digit for about 1 second then `-`
- UNLOCKED shows `OPEN`; LOCKED_OUT shows `Err`
- Admin mode in UNLOCKED shows `PrO6`, where `6` approximates the letter `g`
- Multiplexes the 4 digits at 500 Hz

### seven_seg_decoder.v
- In: `bcd[3:0]`
- Out: `seg[6:0]` (active-low)
- Covers 0–9 plus glyphs: `-` (A), `O` (B), `P` (C), `E` (D), `n` (E), `r` (F)

### top_module.v
- Instantiates and wires all submodules
- LED assignments: `led[0]` ready/entering, `led[1]` unlocked, `led[2]` locked-out, `led[3]` admin
- `led[15:4]` flash on mismatch (2 Hz for about 2 seconds)
- Holds `dp` off and drives the brief per-digit feedback timer

## Digit Entry Flow

```
Normal (admin_sw = 0):
  Set sw_digit[3:0] -> press BTNC (x4) -> press BTNR -> compare

Admin (admin_sw = 1, state = UNLOCKED):
  led[3] on -> set sw_digit[3:0] -> BTNC (x4) -> BTNR saves new master_key
```

## Default Passcode

`1 2 3 4` (`16'h1234`)

## Build and Verification Status

- [x] src/ directory with all 10 .v source files
- [x] sim/ directory with 4 testbench files
- [x] constraints/basys3.xdc
- [x] Synthesis verified in Vivado (no errors)
- [x] Simulation testbenches pass
- [x] Board programmed and all flows tested
