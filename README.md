# Basys 3 Digital Security System

This project implements a 4-digit passcode security system for the Xilinx/Digilent Basys 3 board. The design uses the 100 MHz Basys 3 clock, pushbuttons for entry/submit/reset, switches for digit input/admin mode, LEDs for status, and the four-digit seven-segment display for feedback.

## Project Files

```text
src/
  top_module.v Basys 3 top-level module
  clk_divider.v Creates 1 Hz and 500 Hz clocks from 100 MHz
  debounce.v Synchronizes and debounces button presses
  security_fsm.v IDLE, ENTERING, UNLOCKED, LOCKED_OUT controller
  code_input.v Captures four switch-selected digits
  comparator.v Compares entered code against master key
  admin_module.v Allows admin-mode master key reprogramming
  timer_module.v 30-second lockout timer
  display_controller.v Multiplexes the Basys 3 seven-segment display
  seven_seg_decoder.v Converts digits/status glyphs to active-low segments

sim/
  tb_code_input.v
  tb_comparator.v
  tb_security_fsm.v

constraints/
  basys3.xdc Basys 3 pin constraints

docs/
  plan.md Design reference with module, pin, and state summaries
  Final Project Description for Approval - Son Huynh-1.pdf Original project brief
```

## Basys 3 Controls

| Board control | HDL signal | Function |
| --- | --- | --- |
| 100 MHz clock | `clk` | System clock |
| Center button | `btnC` | Enter the current digit from physical switches SW0-SW3 |
| Right button | `btnR` | Submit the 4-digit code |
| Left button | `btnL` | Reset/clear the system |
| Switches 0-3 | `sw_digit[3:0]` | Current digit value, binary 0-15 |
| Switch 15 | `admin_sw` | Admin mode enable |
| LED 0 | `led[0]` | Ready/entering state |
| LED 1 | `led[1]` | Unlocked state |
| LED 2 | `led[2]` | Locked-out state |
| LED 3 | `led[3]` | Admin mode active |
| LEDs 4-15 | `led[15:4]` | Flash after a wrong submission |
| Seven-segment display | `seg`, `an`, `dp` | Status and brief digit feedback |

The default master passcode after programming the FPGA is `1 2 3 4`.

After admin reprogramming, `btnL` resets the current visible state but keeps the new master passcode. Reprogramming the FPGA restores the default passcode.

Digit values above 9 are clamped to 9 by both normal entry and admin reprogramming.

## Vivado Build and Program Test

1. Open Vivado and create an RTL project.
2. Select the Basys 3 FPGA part: `xc7a35tcpg236-1`.
3. Add every file in `src/` as design sources.
4. Add `constraints/basys3.xdc` as the constraint file.
5. Set `top_module` as the top module.
6. Run Synthesis.
7. Run Implementation.
8. Generate Bitstream.
9. Connect the Basys 3 board by USB, open Hardware Manager, and program the board.

Expected build result: no unconstrained top-level ports. The XDC covers `clk`, `btnC`, `btnR`, `btnL`, physical switches SW0-SW3, physical switch SW15, all 16 LEDs, all 7 segment cathodes, all 4 anodes, and `dp`.

## Board-Level Function Tests

### 1. Reset and Idle Display

1. Press `btnL`.
2. Set physical switch SW15 off.
3. Confirm `led[0]` is on.
4. Confirm `led[1]`, `led[2]`, and `led[3]` are off.
5. Confirm the seven-segment display shows dashes.

This checks `top_module`, `debounce`, `security_fsm`, `display_controller`, and `seven_seg_decoder`.

### 2. Correct Default Code

1. Set physical switch SW15 off.
2. Enter digit `1`: set physical switches SW0-SW3 to `0001`, press `btnC`.
3. Enter digit `2`: set physical switches SW0-SW3 to `0010`, press `btnC`.
4. Enter digit `3`: set physical switches SW0-SW3 to `0011`, press `btnC`.
5. Enter digit `4`: set physical switches SW0-SW3 to `0100`, press `btnC`.
6. Press `btnR`.
7. Confirm `led[1]` turns on.
8. Confirm the display reads `OPEN`.

This checks `code_input`, `comparator`, `security_fsm`, and display output.

### 3. Wrong Code Flash

1. Press `btnL` to reset.
2. Enter a wrong code, such as `1 1 1 1`.
3. Press `btnR`.
4. Confirm the system returns to ready/entry mode.
5. Confirm `led[15:4]` flash briefly.

This checks mismatch detection, fail counting, and the wrong-entry flash logic in `top_module`.

### 4. Lockout After Three Wrong Codes

1. Press `btnL` to reset.
2. Submit three wrong 4-digit codes.
3. Confirm `led[2]` turns on.
4. Confirm the display reads `ERR`.
5. Wait about 30 seconds.
6. Confirm the system returns to idle/ready mode.

This checks the failed-attempt counter, `timer_module`, and the 1 Hz clock from `clk_divider`.

### 5. Admin Reprogramming

1. Press `btnL` to reset.
2. Set physical switch SW15 on.
3. Confirm `led[3]` turns on.
4. Confirm the display reads `PrO6`, where `6` approximates the letter `g`.
5. Enter a new passcode, for example `5 6 7 8`, by setting physical switches SW0-SW3 and pressing `btnC` for each digit.
6. Press `btnR` to save the new code.
7. Set physical switch SW15 off.
8. Press `btnL` to reset the visible state.
9. Enter `1 2 3 4` and press `btnR`; it should fail.
10. Enter `5 6 7 8` and press `btnR`; it should unlock.

This checks `admin_module`, admin gating in `security_fsm`, and the `master_key` connection into `comparator`.

### 6. Digit Clamp Test

1. Press `btnL` to reset.
2. Set physical switches SW0-SW3 to any value above 9, such as `1111`.
3. Press `btnC`.
4. The captured digit should behave as `9`.
5. To confirm on the default code, enter `9 2 3 4` and submit; it should fail.
6. In admin mode, program a code using `1111` as one digit, then test that the matching digit is `9`.

This checks the clamp logic in `code_input` and `admin_module`.

### 7. Reset From Any State

1. Start entering a code and press `btnL`; the entry should clear.
2. Unlock the system and press `btnL`; it should return to idle.
3. Trigger lockout and press `btnL`; it should return to idle immediately.

This checks reset distribution through the top module and all sequential submodules.

## Simulation Tests

The repository includes testbenches for these modules:

| Testbench | Module tested | Main checks |
| --- | --- | --- |
| `sim/tb_code_input.v` | `src/code_input.v` | Digit ordering, `digits_full`, clamp to 9, clear, reset |
| `sim/tb_comparator.v` | `src/comparator.v` | Match, mismatch, no-submit behavior, incomplete-code behavior |
| `sim/tb_security_fsm.v` | `src/security_fsm.v` | State transitions, unlock, lockout after 3 failures, timer release, reset |

### Run With Icarus Verilog

From the project root:

```powershell
mkdir build
iverilog -g2012 -o build/tb_code_input.vvp src/code_input.v sim/tb_code_input.v
vvp build/tb_code_input.vvp

iverilog -g2012 -o build/tb_comparator.vvp src/comparator.v sim/tb_comparator.v
vvp build/tb_comparator.vvp

iverilog -g2012 -o build/tb_security_fsm.vvp src/security_fsm.v sim/tb_security_fsm.v
vvp build/tb_security_fsm.vvp
```

Each test should print `PASS` lines and finish without `FAIL` lines.

### Run With Vivado Simulator

In Vivado, add the `src/` files as design sources and the `sim/` files as simulation sources. Then set each testbench as the simulation top and run Behavioral Simulation:

1. Set `tb_code_input` as top, run simulation, check the Tcl console for only `PASS` messages.
2. Set `tb_comparator` as top, run simulation, check the Tcl console for only `PASS` messages.
3. Set `tb_security_fsm` as top, run simulation, check the Tcl console for only `PASS` messages.

Optional Vivado Tcl command pattern:

```tcl
set_property top tb_code_input [get_filesets sim_1]
launch_simulation
run all
close_sim
```

Repeat with `tb_comparator` and `tb_security_fsm`.

## Manual Module Coverage Checklist

Use this checklist while testing the programmed board:

- `clk_divider.v`: lockout lasts about 30 seconds; seven-segment display refreshes without visible flicker.
- `debounce.v`: one button press enters one digit or one submit action.
- `code_input.v`: four entered digits are accepted in order; a fifth press before submit is ignored.
- `comparator.v`: only the saved master key unlocks the system.
- `security_fsm.v`: idle, entering, unlocked, and locked-out states behave as expected.
- `admin_module.v`: new master key is saved only when physical switch SW15 is on and the system is idle.
- `timer_module.v`: locked-out state clears after about 30 seconds.
- `display_controller.v`: `OPEN`, `ERR`, dashes, and `PrO6` read left-to-right on the Basys 3 display.
- `seven_seg_decoder.v`: digits 0-9 and status glyphs display with active-low segment outputs.
- `top_module.v`: all board inputs and outputs match the Basys 3 constraints.

## Notes

- The Basys 3 seven-segment display is active-low.
- The decimal point is held off with `dp = 1'b1`.
- `an[0]` is the rightmost Basys 3 digit, so the display controller maps logical text position 0 to the leftmost digit.
- The constraints file is written for the Basys 3 board and the `top_module` port names.
