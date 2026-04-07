`timescale 1ns / 1ps

// ============================================================================
// Module: pressing_game_tb
// 
// Description:
//   Full testbench to verify top-level behavior. Redefines parameters to
//   speed up the simulation significantly (shorter delay, shorter debounce).
// ============================================================================
module pressing_game_tb;

    // Simulated Clock Generator Parameters (100MHz)
    localparam CLK_PERIOD = 10;

    // Simulation Overrides
    localparam SIM_SYS_CLOCK_FREQ     = 100_000_000;
    localparam SIM_DEBOUNCE_THRESH    = 5;   // Very short debounce for sim
    localparam SIM_MIN_DELAY_CYCLES   = 50;  // Very short round delay
    localparam SIM_DELAY_RANGE_CYCLES = 20;

    reg clk;
    reg rst_btn;
    reg start_btn;
    reg [3:0] p_btn;

    wire [3:0] anode_out;
    wire [6:0] seg_out;
    wire go_led;
    wire fault_led;
    wire [3:0] winner_led;

    // ------------------------------------------------------------------------
    // Instantiation of the Design Under Test (DUT)
    // ------------------------------------------------------------------------
    top_pressing_game #(
        .SYS_CLOCK_FREQ(SIM_SYS_CLOCK_FREQ),
        .DEBOUNCE_THRESH(SIM_DEBOUNCE_THRESH),
        .MIN_DELAY_CYCLES(SIM_MIN_DELAY_CYCLES),
        .DELAY_RANGE_CYCLES(SIM_DELAY_RANGE_CYCLES)
    ) dut (
        .clk(clk),
        .rst_btn(rst_btn),
        .start_btn(start_btn),
        .p_btn(p_btn),
        .anode_out(anode_out),
        .seg_out(seg_out),
        .go_led(go_led),
        .fault_led(fault_led),
        .winner_led(winner_led)
    );

    // ------------------------------------------------------------------------
    // Clock Generation
    // ------------------------------------------------------------------------
    initial begin
        clk = 0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // ------------------------------------------------------------------------
    // Tasks to simplify testcode
    // ------------------------------------------------------------------------
    task press_start;
        begin
            start_btn = 1;
            # (10 * CLK_PERIOD);
            start_btn = 0;
            # (10 * CLK_PERIOD);
        end
    endtask

    task press_player(input integer p_id);
        begin
            p_btn[p_id] = 1;
            # (10 * CLK_PERIOD);
            p_btn[p_id] = 0;
            # (10 * CLK_PERIOD);
        end
    endtask

    // ------------------------------------------------------------------------
    // Test Sequence
    // ------------------------------------------------------------------------
    initial begin
        // Initialize Inputs
        rst_btn   = 1;
        start_btn = 0;
        p_btn     = 4'b0000;

        // Reset system
        # (10 * CLK_PERIOD);
        rst_btn = 0;
        # (10 * CLK_PERIOD);

        $display("--- TEST 1: Normal Round, Player 1 (Index 0) Wins ---");
        press_start();
        
        // Wait for GO signal
        wait(go_led == 1'b1);
        # (25 * CLK_PERIOD); // Reaction time delay
        
        press_player(0); // P1 presses
        
        // Wait and check
        # (50 * CLK_PERIOD);
        if (winner_led[0] == 1'b1) $display("PASS: Player 1 won the round.");
        else $display("FAIL: Player 1 did not win.");

        $display("--- TEST 2: Normal Round, Player 3 (Index 2) Wins ---");
        press_start();
        wait(go_led == 1'b1);
        # (15 * CLK_PERIOD); 
        press_player(2); // P3 presses
        # (50 * CLK_PERIOD);

        $display("--- TEST 3: Simultaneous Tie, Player 2 and 4 ---");
        press_start();
        wait(go_led == 1'b1);
        # (12 * CLK_PERIOD);
        
        // Simultaneous press
        p_btn[1] = 1'b1;
        p_btn[3] = 1'b1;
        # (10 * CLK_PERIOD);
        p_btn = 4'b0000;
        
        # (50 * CLK_PERIOD);
        if (winner_led[1] == 1'b1) $display("PASS: Tie broken correctly. P2 won.");

        $display("--- TEST 4: Early Press FAULT ---");
        press_start();
        # (10 * CLK_PERIOD);
        
        // Pressing before go_led is high
        press_player(3); 
        
        # (20 * CLK_PERIOD);
        if (fault_led == 1'b1) $display("PASS: Early press detected, FAULT triggered.");
        
        # (100 * CLK_PERIOD);
        $display("Simulation Complete.");
        $finish;
    end

endmodule
