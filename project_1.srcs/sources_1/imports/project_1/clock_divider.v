`timescale 1ns / 1ps

// ============================================================================
// Module: clock_divider
// 
// Description:
//   Generates slow enable ticks from the main FPGA clock. 
//   This is safer than generating actual clocks to avoid clock domain crossings.
//   It produces a 1 kHz enable (for timers/debouncing) and a 500 Hz enable
//   (for 7-segment display multiplexing).
// ============================================================================
module clock_divider #(
    parameter CLK_FREQ = 100_000_000 // System clock frequency in Hz
)(
    input  wire clk,         // System clock
    input  wire rst,         // Synchronous reset
    output reg  tick_1khz,   // 1 kHz pulse output
    output reg  tick_500hz   // 500 Hz pulse output
);

    // Calculate maximum counter values to generate the desired frequencies
    localparam COUNT_1KHZ = CLK_FREQ / 1000;
    localparam COUNT_500HZ = CLK_FREQ / 500;

    // Registers to keep track of the current count
    reg [31:0] count_1khz;
    reg [31:0] count_500hz;

    // ------------------------------------------------------------------------
    // Process: 1 kHz Generator
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            count_1khz <= 0;
            tick_1khz  <= 0;
        end else begin
            if (count_1khz >= (COUNT_1KHZ - 1)) begin
                count_1khz <= 0;
                tick_1khz  <= 1'b1; // Pulse for 1 clock cycle
            end else begin
                count_1khz <= count_1khz + 1;
                tick_1khz  <= 1'b0; // Default state
            end
        end
    end

    // ------------------------------------------------------------------------
    // Process: 500 Hz Generator
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            count_500hz <= 0;
            tick_500hz  <= 0;
        end else begin
            if (count_500hz >= (COUNT_500HZ - 1)) begin
                count_500hz <= 0;
                tick_500hz  <= 1'b1; // Pulse for 1 clock cycle
            end else begin
                count_500hz <= count_500hz + 1;
                tick_500hz  <= 1'b0; // Default state
            end
        end
    end

endmodule
