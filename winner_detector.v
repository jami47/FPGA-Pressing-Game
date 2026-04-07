`timescale 1ns / 1ps

// ============================================================================
// Module: winner_detector
// 
// Description:
//   Monitors the 4 debounced button pulses. Detects the first button pressed
//   and locks its ID. If multiple buttons are pressed on the exact same clock 
//   cycle, it uses a simple priority tie-breaker (P1 > P2 > P3 > P4).
// ============================================================================
module winner_detector (
    input  wire clk,
    input  wire rst,
    input  wire rst_winner,      // Synchronous reset for the round
    input  wire [3:0] btn_pulses, // Pulse array {P4, P3, P2, P1}
    output reg  [1:0] winner_id,  // ID of winner: 0=P1, 1=P2, 2=P3, 3=P4
    output reg  press_detected    // High after a valid press is detected
);

    // ------------------------------------------------------------------------
    // Process: Latch winner based on priority
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst || rst_winner) begin
            winner_id      <= 2'b00;
            press_detected <= 1'b0;
        end else begin
            // Only search for a winner if none has been detected yet
            if (!press_detected) begin
                if (btn_pulses[0]) begin
                    winner_id      <= 2'b00; // P1
                    press_detected <= 1'b1;
                end else if (btn_pulses[1]) begin
                    winner_id      <= 2'b01; // P2
                    press_detected <= 1'b1;
                end else if (btn_pulses[2]) begin
                    winner_id      <= 2'b10; // P3
                    press_detected <= 1'b1;
                end else if (btn_pulses[3]) begin
                    winner_id      <= 2'b11; // P4
                    press_detected <= 1'b1;
                end
            end
        end
    end

endmodule
