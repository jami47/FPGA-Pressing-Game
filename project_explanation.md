# Pressing Game - FPGA Project Explanation

## 1. Project Summary
The Pressing Game is a 4-player reflex testing game designed for an FPGA. Players compete to be the first to press their assigned push button after a valid "GO" signal is given. The system manages the round timing, accurately detects the first player to press, ignores overly early presses, updates player scores, and displays the running scores on a 7-segment display. 

## 2. Functional Requirements
- Supports 4 players with 1 button each.
- Includes a "Start" button to begin rounds and a "Reset" button for total reset.
- Evaluates first-press winner at exactly the system clock speed.
- Detects "Early press" (pressing before the Go signal) and triggers a fault penalty.
- Scores roll from 0-9 and are multiplexed across four 7-segment display digits.

## 3. Assumptions and Design Decisions
- **FSM-Centric Control**: Instead of distributing control logic, a single `game_fsm` orchestrates all state transitions.
- **Accurate to Clock Cycle**: Timing and winner-detection modules take raw debounced button signals directly. Resolving ties is handled deterministically via a hardcoded priority scheme (1 > 2 > 3 > 4).
- **Punitive Early Press**: If a player presses before the GO LED, the system instantly halts the current round and transitions to a FAULT state to discourage cheating.
- **Sim-Ready RTL**: Deep counter periods in debounce and delay circuits are parameterized so simulations can override them and finish in microseconds rather than seconds.

## 4. Full Module Breakdown
1. `clock_divider` - Slices the main FPGA clock down into simple 1 kHz and 500 Hz boolean ticks. Note: To remain synchronously safe, standard clocks are not divided; enable signals are produced instead.
2. `button_sync_debounce` - Syncs incoming async button signals using 2 flip-flops, followed by a time-based debouncer.
3. `round_delay_generator` - Uses a simple free-running counter synced at start-press to produce pseudo-random delays. 
4. `reaction_timer` - Tracks milliseconds elapsed. Currently used for underlying timekeeping but can easily be adapted for an external LCD readout.
5. `winner_detector` - Analyzes multi-bit presses and locks onto the first rising edge, outputting an identified winner index (0, 1, 2, or 3).
6. `score_manager` - Holds four 4-bit registers to count the wins of all 4 players up to 9 each.
7. `display_controller` - Steps via the 500 Hz enable tick to continuously display each player's score concurrently.
8. `seven_seg_decoder` - Hexadecimal to Common-Anode 7-segment decoder table.
9. `game_fsm` - The primary state machine directing traffic.
10. `top_pressing_game` - Standard wire-wrapper that connects the 9 submodules together and exposes the physical I/O ports.

## 5. Data Flow Explanation
When you push a player button, the **raw signal** enters the `button_sync_debounce` module. It gets aligned to the clock, smoothed out, and emitted as a brief 1-cycle **pulse**.

These 4 pulses enter the `winner_detector` module, which is waiting for a valid entry. When the `game_fsm` asserts `timer_en` (telling the system a GO signal is active), the `winner_detector` latches the first pulse's ID into `winner_id` and fires `press_detected`. 

The `game_fsm` sees the `press_detected` signal go high, immediately disables the GO signal, goes into the `UPDATE_SCORE` state, and fires `update_score`. 

The `score_manager` sees `update_score`, looks at the `winner_id`, and increments P2's score. The `display_controller` takes the 4 static scores and rapid-fires them to the 7 segment displays.

## 6. FSM Design and State Transition Explanation
- **ST_IDLE**: The game awaits the start push.
- **ST_PREPARE**: Sets up flip flops, clears out stale data, locks in a random wait time.
- **ST_WAIT_DELAY**: Random time counting down. If any player strikes a button, go to FAULT. 
- **ST_WAIT_FOR_PRESS**: LED is ON. Valid game time. Wait until `press_detected`.
- **ST_UPDATE_SCORE**: Add +1 to the recognized player's score.
- **ST_DONE**: Waits to show the user the winner LED. A Start button press puts it back to PREPARE.
- **ST_FAULT**: Fault LED lit up, punishing early presses. Stays locked out until Start is pressed again.

## 7. Vivado Simulation Steps
1. Add `pressing_game_tb.v` and all source `.v` files to a Vivado project.
2. In Project Manager, ensure `pressing_game_tb` is the **Top Module** under Simulation Sources.
3. Click **Run Simulation** -> **Run Behavioral Simulation**.
4. In the waveform viewer, drag the `winner_id`, `state`, and `score_p*` signals over to visually inspect. 
5. Zoom out. You will clearly see the `p_btn` pulses initiating state changes and score updates. 

## 8. FPGA Board Implementation Notes
Target Device: **Xilinx Artix-7 xc7a35ticpg236-1L**.
1. Add your `.xdc` constants file to the Constraints tab in Vivado.
2. The provided `pins.xdc` file has placeholders like `<CLK_PIN>`. You must open your specific board's manual (e.g. Basys 3 Reference Manual) and find the physical package pins.
    - Example: `<CLK_PIN>` is usually `W5`. `<P1_PIN>` might be `U18`.
3. Set `top_pressing_game` as Top in **Design Sources**.
4. Click **Generate Bitstream**. Let Synthesis + Implementation finish.
5. Open Hardware Manager -> Open Target -> Program Device.

## 9. Learning Modifications
As a beginner, useful ways to build on this project: 
- Change the max score from 9 to 99, putting only 2 player scores on the 4-digit display, or cycle between scores via a switch.
- Modify `reaction_timer` to pipe the exact millisecond response time out to the unused LEDs or display digits.
