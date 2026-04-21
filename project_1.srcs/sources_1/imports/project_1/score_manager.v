`timescale 1ns / 1ps

// ============================================================================
// Module: score_manager
// 
// Description:
//   Maintains the scores for all 4 players. When `update_score` is pulsed,
//   the register matching `winner_id` is incremented. Cap at 9 to display
//   cleanly as single digits. Resets system-wide.
// ============================================================================
module score_manager (
    input  wire clk,
    input  wire rst,
    input  wire update_score,    // 1-cycle pulse to trigger increment
    input  wire [1:0] winner_id, // 0=P1, 1=P2, 2=P3, 3=P4
    output reg  [3:0] score_p1,
    output reg  [3:0] score_p2,
    output reg  [3:0] score_p3,
    output reg  [3:0] score_p4
);

    // ------------------------------------------------------------------------
    // Process: Score Increment Logic
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            score_p1 <= 4'd0;
            score_p2 <= 4'd0;
            score_p3 <= 4'd0;
            score_p4 <= 4'd0;
        end else if (update_score) begin
            case (winner_id)
                2'b00: if (score_p1 < 9) score_p1 <= score_p1 + 1; else score_p1 <= 0;
                2'b01: if (score_p2 < 9) score_p2 <= score_p2 + 1; else score_p2 <= 0;
                2'b10: if (score_p3 < 9) score_p3 <= score_p3 + 1; else score_p3 <= 0;
                2'b11: if (score_p4 < 9) score_p4 <= score_p4 + 1; else score_p4 <= 0;
            endcase
        end
    end

endmodule
