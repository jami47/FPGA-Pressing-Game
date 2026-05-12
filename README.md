# FPGA 4-Player Pressing Game

![FPGA Setup](fpga.jpeg)

## Overview
This is a synchronous 4-player reaction-time game designed in Verilog for the Xilinx Artix-7 FPGA (specifically mapped for the Digilent Basys 3 board). The project uses a custom hardware Finite State Machine (FSM) to handle game logic, tie-breaking priority encoders to detect the absolute first input, and a multiplexed 7-segment display controller to keep track of scores without relying on any software overhead.

## How to Play
1. **Start a Round**: Flip **Switch 15** (the leftmost switch) to begin.
2. **Wait**: A pseudo-random delay timer will run internally. Wait for the **GO LED** (`LD0`) to turn on.
3. **Press**: As soon as the GO LED is on, players race to press their assigned directional button (**Left, Right, Up, or Down**).
4. **Win**: The absolute first person to press gets a point! Their corresponding Winner LED (`LD1`-`LD4`) will light up, and their score will visibly increment on the 7-segment display.
5. **Fault**: If anyone presses their button *before* the GO LED turns on, the **FAULT LED** (`LD14`) turns on, and the round is immediately voided.
6. **Next Round**: Toggle Switch 15 off and back on to start a new round. Use the Center Button to hard-reset the entire system and reset all scores to 0.

---

## How to Flash to your FPGA (Tutorial)

This project was built using **Vivado 2023.1**. To compile and burn this project onto your own FPGA, follow these steps:

### 1. Open the Project
Clone this repository and open the `project_1.xpr` file in Xilinx Vivado.

### 2. Verify Pin Constraints
The project relies on the `pins.xdc` constraints file, which is currently configured for the **Digilent Basys 3** board (Artix-7 `xc7a35ticpg236-1L`). 
* If you are using a Basys 3, you do not need to change anything. 
* If you are using a different board, open `pins.xdc` under the Constraints folder and update the `PACKAGE_PIN` values to match the I/O pins listed in your specific board's reference manual.

### 3. Generate Bitstream
* In the left-hand "Flow Navigator" panel, click on **Generate Bitstream**.
* Click "Yes" if it asks to launch Implementation.
* Wait for Synthesis, Implementation, and Routing to finish. This may take a few minutes. You should eventually see a popup stating: *"Bitstream Generation successfully completed."*

### 4. Program the Board
* Plug your FPGA board into your computer via USB and turn the power switch ON.
* In Vivado, click **Open Hardware Manager** (at the bottom of the Flow Navigator).
* Click the green bar at the top that says **Open target**, then select **Auto Connect**. Your FPGA chip should appear in the Hardware window.
* Right-click your FPGA chip (e.g., `xc7a35t_0`) and select **Program Device**. 
* Ensure the Bitstream file points to your newly generated `.bit` file and click **Program**.

Once the progress bar finishes, the game is officially live on your board!
