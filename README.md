# Hangman VGA FPGA

A small Hangman game written in **SystemVerilog** for the **Terasic DE1-SoC** board. The game runs in FPGA logic without an embedded CPU or framebuffer. Video output is 640×480 VGA.

This is an initial RTL implementation. It has **not yet been verified on physical hardware**.

## Features

- Eight aviation-themed six-letter words stored in ROM
- 26-letter onscreen alphabet with highlighted selection
- Six incorrect guesses before losing
- Hangman drawing, revealed letters, and win/loss screens
- Pseudorandom selection on restart using a 16-bit LFSR
- Four onboard push-button controls with debouncing
- Small 5×7 pixel font and fully combinational VGA renderer
- Simple game-logic testbench

## Controls

| DE1-SoC button | Action |
| --- | --- |
| KEY0 | Next letter |
| KEY1 | Previous letter |
| KEY2 | Guess selected letter |
| KEY3 | Restart with a new word |

The game powers up with RUNWAY as the initial word. Press **KEY3** to select a pseudorandom word. The six small blocks show remaining guesses (green) and wrong guesses (red). On a loss, the answer is revealed.

## Project files

```text
rtl/
  hangman_top.sv       top-level pin-facing connections and LFSR
  vga_timing.sv        640x480 timing and sync
  button_pulse.sv      ~20 ms button debounce
  hangman_game.sv      selection, misses, win/loss FSM
  word_rom.sv          eight six-letter words
  font5x7.sv           uppercase font ROM
  hangman_renderer.sv  VGA pixel graphics
sim/
  tb_hangman_game.sv   logic-level testbench
```

## Quartus setup

1. Open Intel Quartus Prime and make a **Cyclone V / DE1-SoC** project, using `hangman_top` as the top-level entity.
2. Add all `rtl/*.sv` files.
3. Import the official **DE1-SoC** board pin assignment file or assign `CLOCK_50`, `KEY[3:0]`, `LEDR[9:0]`, and all `VGA_*` signals from the board manual. **This repository does not include validated pin constraints.**
4. Compile and inspect any timing warnings.
5. Connect the DE1-SoC VGA connector to a compatible display and program the FPGA.

The 50 MHz oscillator is divided by two to make a **25 MHz VGA clock**, giving approximately **59.52 Hz** rather than an exact 59.94/60 Hz. Most VGA displays tolerate it, but display compatibility needs hardware validation.

## Simulation

With Icarus Verilog installed:

```bash
iverilog -g2012 -s tb_hangman_game -o hangman_sim \
  rtl/word_rom.sv rtl/hangman_game.sv sim/tb_hangman_game.sv
vvp hangman_sim
```

The testbench checks winning RUNWAY, losing after six wrong guesses, ignoring duplicate guesses, and resetting. To simulate the full display, also include the VGA and rendering modules in your simulator.

## Notes

- The initial registers rely on FPGA power-up initialization supported by Cyclone V. Other FPGA families may need explicit reset logic.
- The LFSR is for simple word variety, not cryptographic randomness.
- Rendering uses arithmetic on pixel coordinates and a font lookup. Timing and resource usage should be checked in Quartus before deployment.
- The graphical interface is designed for a 640×480 display; no HDMI or Nios processor is required.

## Next steps

Hardware validation on the DE1-SoC, VGA screenshots, and optional PS/2 keyboard input.
