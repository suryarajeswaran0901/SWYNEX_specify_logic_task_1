# Task 01: Specify Logic (VLSI Design Internship)

## Objective
Specify the logic of a simulated digital controller, write a truth table with clock/reset assumptions, and verify a Verilog model against the supplied practice data.

## Function
y = ~reset & enable & input_a & input_b
(derived from the expected_output column of practice-data.csv)

## Assumptions
- Single clock, output registered on the rising edge
- Active-high synchronous reset
- Active-high enable; y = 0 when disabled
- Valid inputs are 0 or 1 only; missing or other values are rejected

## Tools
Icarus Verilog, GTKWave, VS Code (Ubuntu)

## Files
- data/practice-data.csv: original input (unchanged)
- data/data-dictionary.csv: field definitions
- docs/truth-table.md: truth table and assumptions
- src/logic.v: design (DUT)
- src/tb.v: testbench
- results/sim-log.txt: simulation output
- results/waveform.png: waveform screenshot
- results/validation-results.csv: validation cases

## How to reproduce
Run from the project folder:

    iverilog -o sim src/logic.v src/tb.v
    vvp sim | tee results/sim-log.txt
    gtkwave results/wave.vcd

## Results
- practice-data.csv: 16 rows checked, 0 failures
- V01 normal input: PASS
- V02 missing input (x): PASS
- V03 constraint violation: PASS

Test cases V01 to V03 are synthetic, defined inside tb.v.

![Waveform](/results/waveform.png)

In the waveform, y goes high at T8 (first pulse) and at V01 (last pulse). The red x values at the end are the missing-input test V02.

## Changes made
Original data unchanged. No values were silently replaced.

## Limitations
- Simulation only; no synthesis or timing analysis
- V03 is checked by the testbench, since a 1-bit signal cannot hold the value 2
- Clock and reset style are my own assumptions; the data has no clock column
- y is unknown (x) until the first clock edge, since there is no power-up value
