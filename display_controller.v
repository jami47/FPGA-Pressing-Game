`timescale 1ns / 1ps

// ============================================================================
// Module: display_controller
// 
// Description:
//   Multiplexes 4 internal BCD scores onto the 4-digit 7-segment display.
//   It cycles through the digits one by one every time `tick_500hz` goes high.
// ============================================================================
module display_controller (
    input  wire clk,
    input  wire rst,
    input  wire tick_500hz,      // Multiplexing enable from clock divider
    input  wire [3:0] score_p1,
    input  wire [3:0] score_p2,
    input  wire [3:0] score_p3,
    input  wire [3:0] score_p4,
    output reg  [3:0] anode,      // Active-low digit select
    output wire [6:0] segment     // Active-low segment outputs
);

    reg [1:0] digit_select;    // 00 to 11
    reg [3:0] current_hex;

    // ------------------------------------------------------------------------
    // Process: Multiplex counter
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            digit_select <= 2'b00;
        end else if (tick_500hz) begin
            digit_select <= digit_select + 1;
        end
    end

    // ------------------------------------------------------------------------
    // Process: Anode and data routing based on digit_select
    // ------------------------------------------------------------------------
    always @(*) begin
        // Defaults to avoid inferred latches
        anode = 4'b1111;
        current_hex = 4'h0;

        case(digit_select)
            // Assuming P1 is rightmost digit, P4 is leftmost
            2'b00: begin
                anode = 4'b1110; 
                current_hex = score_p1;
            end
            2'b01: begin
                anode = 4'b1101; 
                current_hex = score_p2;
            end
            2'b10: begin
                anode = 4'b1011; 
                current_hex = score_p3;
            end
            2'b11: begin
                anode = 4'b0111; 
                current_hex = score_p4;
            end
        endcase
    end

    // ------------------------------------------------------------------------
    // Sub-module instantiation: 7-segment decoder
    // ------------------------------------------------------------------------
    seven_seg_decoder decoder_inst (
        .hex_in(current_hex),
        .seg_out(segment)
    );

endmodule
