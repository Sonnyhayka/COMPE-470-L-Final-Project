# Digital Security System – Xilinx Basys 3 (Verilog)

## Overview
4-digit passcode security system on Basys 3. FSM-based with admin reprogramming and 30-second lockout after 3 failed attempts.

---

## File Structure

```
COMPE 470L F/
├── plan.md
├── src/
│   ├── top_module.v
│   ├── clk_divider.v
│   ├── debounce.v
│   ├── security_fsm.v
│   ├── code_input.v
│   ├── comparator.v
│   ├── admin_module.v
│   ├── timer_module.v
│   ├── display_controller.v
│   └── seven_seg_decoder.v
├── sim/
│   ├── tb_security_fsm.v
│   ├── tb_code_input.v
│   └── tb_comparator.v
└── constraints/
    └── basys3.xdc
```

---

## Pin Assignments

| Signal      | FPGA Pin | Function                        |
|-------------|----------|---------------------------------|
| `clk`       | W5       | 100 MHz system clock            |
| `btnC`      | U18      | Enter current digit             |
| `btnR`      | T17      | Submit full 4-digit code        |
| `btnL`      | W19      | Clear entry / global reset      |
| `sw[3:0]`   | V17–W17  | Digit value input (0–9)         |
| `sw[15]`    | R2       | Admin mode enable               |
| `led[0]`    | U16      | System LOCKED indicator         |
| `led[1]`    | E19      | System UNLOCKED indicator       |
| `led[2]`    | U19      | LOCKED OUT indicator            |
| `led[3]`    | V19      | Admin mode active               |
| `led[15:4]` | misc     | Flash on wrong entry            |
| `seg[6:0]`  | W7–U7    | 7-segment cathodes              |
| `an[3:0]`   | U2–W4    | Digit anodes (active-low)       |
| `dp`        | V7       | Decimal point (off)             |

---

## Modules

### clk_divider.v
- In: `clk` (100 MHz)
- Out: `clk_1hz`, `clk_500hz`, `clk_debounce` (~1 kHz)
- Counter-based, no PLL

### debounce.v
- In: `clk_debounce`, `btn_raw`
- Out: `btn_clean` (single-cycle pulse)
- 2-FF synchronizer + stable counter

### security_fsm.v
States (one-hot):
- `IDLE 4'b0001` – waiting; display `----`
- `ENTERING 4'b0010` – collecting digits
- `UNLOCKED 4'b0100` – correct code; display `OPEn`; led[1] ON
- `LOCKED_OUT 4'b1000` – 3 failures; display `Err`; 30-sec timer

Transitions:
- IDLE → ENTERING on first BTNC
- ENTERING → UNLOCKED on BTNR + match
- ENTERING → IDLE on BTNR + mismatch (fail_count < 3); fail_count++
- ENTERING → LOCKED_OUT on BTNR + mismatch + fail_count == 2
- LOCKED_OUT → IDLE on timer_done; fail_count reset
- Any → IDLE on BTNL

### code_input.v
- In: `clk`, `rst`, `btn_enter`, `sw_digit[3:0]`
- Out: `entered_code[15:0]`, `digits_full`, `digit_index[1:0]`
- Clamps sw_digit > 9 to 9
- Resets on rst

### comparator.v
- In: `entered_code[15:0]`, `master_key[15:0]`, `btn_submit`
- Out: `match`, `mismatch`
- Combinational equality; outputs valid when btn_submit asserted

### admin_module.v
- In: `clk`, `admin_sw`, `btn_enter`, `btn_submit`, `sw_digit[3:0]`, `state`
- Out: `master_key[15:0]`
- Active only when admin_sw=1 AND state=IDLE
- Same digit-entry flow as normal user
- Default: `16'h1234`

### timer_module.v
- In: `clk_1hz`, `start`
- Out: `done`
- Counts 30 × 1 Hz ticks; resets when start goes low

### display_controller.v
- In: `clk_500hz`, `state[3:0]`, `entered_code[15:0]`, `digit_index[1:0]`, `brief_timer[1:0]`
- Out: `seg[6:0]`, `an[3:0]`
- IDLE → `----`; ENTERING → digit shown 1 sec then `-`; UNLOCKED → `OPEn`; LOCKED_OUT → `Err`
- Admin mode → `Ad` prefix then same masking
- Multiplexes 4 digits at 500 Hz

### seven_seg_decoder.v
- In: `bcd[3:0]`
- Out: `seg[6:0]` (active-low)
- Covers 0–9 plus: `-` (A), `O` (B), `P` (C), `E` (D), `n` (E), `r` (F)

### top_module.v
- Instantiates all modules
- LED assignments: led[0]=locked, led[1]=unlocked, led[2]=locked_out, led[3]=admin
- led[15:4] flash on mismatch (2 Hz for 2 sec)

---

## Digit Entry Flow

```
Normal (SW[15]=0):
  Set SW[3:0] → press BTNC (×4) → press BTNR → compare

Admin (SW[15]=1, state=IDLE):
  led[3] ON → set SW[3:0] → BTNC (×4) → BTNR saves new master_key
```

## Default Passcode
`1-2-3-4` (`16'h1234`)

---

## Implementation Checklist
- [ ] Create src/ directory and all 10 .v source files
- [ ] Create sim/ directory and 3 testbench files
- [ ] Create constraints/basys3.xdc
- [ ] Verify synthesis in Vivado (no errors)
- [ ] Run simulation testbenches
- [ ] Program board and test all flows
