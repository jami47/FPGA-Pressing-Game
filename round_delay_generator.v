`timescale 1ns / 1ps

// ============================================================================
// Module: round_delay_generator
// 
// Description:
//   Generates a pseudo-random wait delay counting down system clock cycles.
//   It captures a fast-running counter at the moment `load_delay` is pulsed
//   (usually when the user presses Start). 
//   It then counts down from that captured value whenever `timer_en` is high.
//   When the countdown reaches 0, it asserts `delay_done`.
// ============================================================================
module round_delay_generator #(
    parameter MIN_DELAY = 100_000_000,   // e.g. 1 second at 100MHz
    parameter DELAY_RANGE = 200_000_000  // Will add up to 2 seconds of random time
)(
    input  wire clk,
    input  wire rst,
    input  wire load_delay,  // Pulse to snapshot pseudo-random delay and start
    input  wire timer_en,    // Enable countdown
    output reg  delay_done   // High when countdown finishes
);

    // Free-running fast counter to act as a source of pseudo-randomness
    // It constantly wraps around. Size depends on DELAY_RANGE.
    reg [31:0] lfsr_counter;
    
    // The actual countdown register for the delay phase
    reg [31:0] delay_counter;

    // ------------------------------------------------------------------------
    // Process: Free-running PRNG Counter
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            lfsr_counter <= 0;
        end else begin
            if (lfsr_counter >= DELAY_RANGE - 1) begin
                lfsr_counter <= 0;
            end else begin
                lfsr_counter <= lfsr_counter + 1;
            end
        end
    end

    // ------------------------------------------------------------------------
    // Process: Countdown Timer
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            delay_counter <= 0;
            delay_done    <= 1'b0;
        end else begin
            if (load_delay) begin
                // Capture the snapshot plus the minimum delay
                delay_counter <= MIN_DELAY + lfsr_counter;
                delay_done    <= 1'b0;
            end else if (timer_en && !delay_done) begin
                if (delay_counter == 0) begin
                    delay_done <= 1'b1;
                end else begin
                    delay_counter <= delay_counter - 1;
                    delay_done    <= 1'b0;
                end
            end else if (!timer_en) begin
                // Keep delay_done low if timer isn't running
                delay_done <= 1'b0;
            end
        end
    end

endmodule
