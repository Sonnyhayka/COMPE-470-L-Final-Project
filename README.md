# Basys 3 Passcode Lock

A 4-digit passcode lock in Verilog for the Basys 3 FPGA board. You enter digits with the switches and buttons, the board tells you if the code is right, and three wrong codes in a row lock it for 30 seconds.

The default code is `1 2 3 4`. Reprogramming the FPGA puts it back to that.

## Controls

| Control | What it does |
| --- | --- |
| SW0-SW3 | The digit to enter (binary; anything above 9 counts as 9) |
| Center button | Enter the digit |
| Right button | Submit the code |
| Left button | Clear and go back to the start |
| SW15 | Change-code mode |
| LED 0 | Ready |
| LED 1 | Unlocked |
| LED 2 | Locked out |
| LED 3 | Change-code mode is on |
| LEDs 4-15 | Flash after a wrong code |

The display shows dashes while waiting, `OPEN` when unlocked, `ERR` when locked out, and `PrO6` in change-code mode.

## How it works

- Enter four digits, then press the right button.
- Right code: it unlocks. Wrong code: the LEDs flash and you try again.
- After three wrong codes it locks for 30 seconds. The left button does not end the lockout early, and it does not reset the wrong-code count.
- To change the code, unlock it first, then turn on SW15, enter the four new digits and press the right button. Turn SW15 off and press the left button to lock again.

## Build it

In Vivado, make an RTL project for part `xc7a35tcpg236-1`, add everything in `src/` and `constraints/basys3.xdc`, set `top_module` as top, then synthesize, implement, generate the bitstream and program the board.

## Run the tests

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/). From the project folder:

```
mkdir build
iverilog -g2012 -o build/tb_code_input.vvp src/code_input.v sim/tb_code_input.v
vvp build/tb_code_input.vvp
iverilog -g2012 -o build/tb_comparator.vvp src/comparator.v sim/tb_comparator.v
vvp build/tb_comparator.vvp
iverilog -g2012 -o build/tb_security_fsm.vvp src/security_fsm.v sim/tb_security_fsm.v
vvp build/tb_security_fsm.vvp
iverilog -g2012 -o build/tb_admin_module.vvp src/admin_module.v sim/tb_admin_module.v
vvp build/tb_admin_module.vvp
```

Each one prints `PASS` lines and stops with an error if anything fails.

## Layout

- `src/` the design (`top_module.v` is the top)
- `sim/` testbenches
- `constraints/` Basys 3 pin file
- `docs/` design notes and the original project brief
