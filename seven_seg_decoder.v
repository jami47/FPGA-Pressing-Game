`timescale 1ns / 1ps

// ============================================================================
// Module: seven_seg_decoder
// 
// Description:
//   A combinational block that takes a 4-bit binary digit (0-9) and 
//   converts it to a 7-segment display pattern.
//   Assumes common anode 7-segment displays (low active segments).
//   Mapping: seg_out = {g, f, e, d, c, b, a}
// ============================================================================
module seven_seg_decoder (
    input  wire [3:0] hex_in,
    output reg  [6:0] seg_out
);

    // ------------------------------------------------------------------------
    // Combinational Logic for Decoder
    // ------------------------------------------------------------------------
    always @(*) begin
        case (hex_in)
            4'h0: seg_out = 7'b1000000; // 0
            4'h1: seg_out = 7'b1111001; // 1
            4'h2: seg_out = 7'b0100100; // 2
            4'h3: seg_out = 7'b0110000; // 3
            4'h4: seg_out = 7'b0011001; // 4
            4'h5: seg_out = 7'b0010010; // 5
            4'h6: seg_out = 7'b0000010; // 6
            4'h7: seg_out = 7'b1111000; // 7
            4'h8: seg_out = 7'b0000000; // 8
            4'h9: seg_out = 7'b0010000; // 9
            default: seg_out = 7'b1111111; // Off for others
        endcase
    end

endmodule
