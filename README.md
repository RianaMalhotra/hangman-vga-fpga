# Hangman VGA FPGA

A small Hangman game written in **SystemVerilog** for the **Terasic DE1-SoC** board. The game runs in FPGA logic without an embedded CPU or framebuffer. Video output is 640×480 VGA.

The game has been tested on physical DE1-SoC hardware (developer-reported).

## Features

- Eight general six-letter words stored in ROM
- 26-letter onscreen alphabet with highlighted selection
- Six incorrect guesses before losing
- Hangman drawing, revealed letters, and win/loss screens
- Pseudorandom selection on restart using a 16-bit LFSR
- Four onboard push-button controls with debouncing
- Small 5×7 pixel font and fully combinational VGA renderer
- Simple game-logic testbench

## Architecture

```mermaid
flowchart TD
    CLK[50 MHz clock] --> DIV[25 MHz pixel clock]
    DIV --> VGA[VGA timing]
    DIV --> RNG[LFSR]
    KEY[Push buttons] --> BTN[Debounce]
    BTN --> FSM[Hangman game FSM]
    RNG --> FSM
    ROM[Word ROM] --> FSM
    FSM --> PIX[Pixel renderer]
    ROM --> PIX
    FONT[Font ROM] --> PIX
    VGA --> PIX
    PIX --> OUT[VGA display]
```

## Controls

| DE1-SoC button | Action |
| --- | --- |
| KEY0 | Next letter |
| KEY1 | Previous letter |
| KEY2 | Guess selected letter |
| KEY3 | Restart with a new word |

The game powers up with PUZZLE as the initial word. Press **KEY3** to select a pseudorandom word. The six small blocks show remaining guesses (green) and wrong guesses (red). On a loss, the answer is revealed.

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
  tb_vga_timing.sv     VGA frame timing testbench
```

## Verification

The game-logic testbench covers win/loss detection, duplicate guesses, and restart behavior. The VGA timing testbench checks pixel counters, sync pulse lengths and active video area. GitHub Actions runs both testbenches, full RTL elaboration and Verilator lint.

## Notes

- The initial registers rely on FPGA power-up initialization supported by Cyclone V. Other FPGA families may need explicit reset logic.
- The LFSR is for simple word variety, not cryptographic randomness.
- Rendering uses arithmetic on pixel coordinates and a font lookup. Synthesis resource and timing reports are not included.
- The graphical interface is designed for a 640×480 display; no HDMI or Nios processor is required.
