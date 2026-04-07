`timescale 1ns / 1ps

// ============================================================================
// Module: reaction_timer
// 
// Description:
//   Counts clock cycles while `timer_en` is high. Provides a way to measure
//   reaction time precisely. The value resets when `rst_timer` is pulsed.
// ============================================================================
module reaction_timer (
    input  wire clk,
    input  wire rst,
    input  wire rst_timer,   // Synchronous reset just for the timer
    input  wire timer_en,    // Enable counting
    output reg [31:0] time_count // Number of clock cycles measured
);

    // ------------------------------------------------------------------------
    // Process: Timer counting logic
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst || rst_timer) begin
            time_count <= 0;
        end else if (timer_en) begin
            // Increment clock cycles. Can be converted to ms later if desired.
            time_count <= time_count + 1;
        end
        // If not enabled and not reset, retains the old count automatically.
    end

endmodule
