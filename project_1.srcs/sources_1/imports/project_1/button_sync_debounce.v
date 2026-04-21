`timescale 1ns / 1ps

// ============================================================================
// Module: button_sync_debounce
// 
// Description:
//   Synchronizes a raw button input to the system clock to avoid metastability.
//   Then debounces the signal and produces a single 1-clock-cycle pulse 
//   when the button transitions from released to pressed.
// ============================================================================
module button_sync_debounce #(
    parameter THRESHOLD = 10_00_000 // Number of clock cycles to wait for debounce (e.g., 100M / 100 = 10ms for 100MHz)
)(
    input  wire clk,       // System clock
    input  wire rst,       // Synchronous reset
    input  wire btn_in,    // Raw, asynchronous button input
    output reg  btn_pulse  // 1-cycle pulse when button is pressed
);

    // ------------------------------------------------------------------------
    // 1. Two-Stage Synchronizer
    // ------------------------------------------------------------------------
    reg sync_0;
    reg sync_1;

    always @(posedge clk) begin
        if (rst) begin
            sync_0 <= 1'b0;
            sync_1 <= 1'b0;
        end else begin
            sync_0 <= btn_in;
            sync_1 <= sync_0;  // sync_1 is the synchronous button signal
        end
    end

    // ------------------------------------------------------------------------
    // 2. Debouncer and Edge Detector
    // ------------------------------------------------------------------------
    reg [31:0] debounce_counter;
    reg state;         // 0: released, 1: pressed
    reg prev_state;    // To detect rising edge

    always @(posedge clk) begin
        if (rst) begin
            debounce_counter <= 0;
            state            <= 1'b0;
            prev_state       <= 1'b0;
            btn_pulse        <= 1'b0;
        end else begin
            // Shift history for edge detection
            prev_state <= state;
            
            // Set the btn_pulse exactly when state transitions from 0 to 1
            if (state == 1'b1 && prev_state == 1'b0) begin
                btn_pulse <= 1'b1;
            end else begin
                btn_pulse <= 1'b0;
            end

            // Debouncing logic based on continuous same-value reading
            if ((sync_1 == 1'b1) && (state == 1'b0)) begin
                if (debounce_counter >= THRESHOLD) begin
                    state <= 1'b1;
                    debounce_counter <= 0;
                end else begin
                    debounce_counter <= debounce_counter + 1;
                end
            end else if ((sync_1 == 1'b0) && (state == 1'b1)) begin
                if (debounce_counter >= THRESHOLD) begin
                    state <= 1'b0;
                    debounce_counter <= 0;
                end else begin
                    debounce_counter <= debounce_counter + 1;
                end
            end else begin
                // Reset counter if button bounces back before threshold is reached
                debounce_counter <= 0;
            end
        end
    end

endmodule
