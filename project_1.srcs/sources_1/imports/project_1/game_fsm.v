`timescale 1ns / 1ps

// ============================================================================
// Module: game_fsm
// 
// Description:
//   The central control unit for the Pressing Game. Determines the sequence
//   of events: Idle -> Prepare Delay -> Wait Delay -> Wait For Press ->
//   Update Score -> Done. Handles early press faults aggressively by aborting.
// ============================================================================
module game_fsm (
    input  wire clk,
    input  wire rst,
    
    // External Controls
    input  wire start_pulse,     // from start button debouncer
    input  wire [3:0] btn_pulses,// from player button debouncers
    
    // Delay Generator Interface
    input  wire delay_done,
    output reg  load_delay,
    output reg  delay_en,
    
    // Timer Interface
    output reg  timer_en,
    output reg  rst_timer,
    
    // Winner Detector Interface
    input  wire press_detected,
    output reg  rst_winner,
    
    // Score Manager Interface
    output reg  update_score,
    
    // Output Status
    output reg  go_signal,       // LED indicator for valid press time
    output reg  fault_signal,    // LED indicator for early press fault
    output reg  winner_led_en    // Enables winner LED indicator to shine
);

    // ------------------------------------------------------------------------
    // FSM State Encodings (One-Hot or binary, using parameters)
    // ------------------------------------------------------------------------
    localparam ST_IDLE           = 3'd0;
    localparam ST_PREPARE        = 3'd1;
    localparam ST_WAIT_DELAY     = 3'd2;
    localparam ST_WAIT_FOR_PRESS = 3'd3;
    localparam ST_UPDATE_SCORE   = 3'd4;
    localparam ST_DONE           = 3'd5;
    localparam ST_FAULT          = 3'd6;

    reg [2:0] state, next_state;

    // ------------------------------------------------------------------------
    // Process: Sequential State Register
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            state <= ST_IDLE;
        end else begin
            state <= next_state;
        end
    end

    // ------------------------------------------------------------------------
    // Process: Combinational Next-State and Output Logic
    // ------------------------------------------------------------------------
    always @(*) begin
        // Default register assignments for outputs to prevent latches
        next_state    = state;
        load_delay    = 1'b0;
        delay_en      = 1'b0;
        timer_en      = 1'b0;
        rst_timer     = 1'b0;
        rst_winner    = 1'b0;
        update_score  = 1'b0;
        go_signal     = 1'b0;
        fault_signal  = 1'b0;
        winner_led_en = 1'b0;

        case (state)
            // State: IDLE
            // Wait for user to press Start.
            ST_IDLE: begin
                rst_timer  = 1'b1;
                rst_winner = 1'b1;
                if (start_pulse) begin
                    next_state = ST_PREPARE;
                end
            end

            // State: PREPARE
            // Pulse load_delay to capture random value.
            ST_PREPARE: begin
                rst_timer  = 1'b1;
                rst_winner = 1'b1;
                load_delay = 1'b1;
                next_state = ST_WAIT_DELAY;
            end

            // State: WAIT_DELAY
            // Wait for delay to count down. Check for early pressing.
            ST_WAIT_DELAY: begin
                delay_en = 1'b1;
                if (btn_pulses != 4'b0000) begin
                    // Somebody pressed early!
                    next_state = ST_FAULT;
                end else if (delay_done) begin
                    next_state = ST_WAIT_FOR_PRESS;
                end
            end

            // State: WAIT_FOR_PRESS
            // Delay is over. Give GO signal. Start measuring reaction time.
            ST_WAIT_FOR_PRESS: begin
                go_signal = 1'b1;
                timer_en  = 1'b1;
                if (press_detected) begin
                    next_state = ST_UPDATE_SCORE;
                end
            end

            // State: UPDATE_SCORE
            // Pulse score update for 1 cycle. Timer stops counting automatically.
            ST_UPDATE_SCORE: begin
                update_score = 1'b1;
                next_state   = ST_DONE;
            end

            // State: DONE
            // Wait for Start to be pressed to begin a new round.
            ST_DONE: begin
                winner_led_en = 1'b1; // Signal top module to light up winner LED
                if (start_pulse) begin
                    next_state = ST_PREPARE;
                end
            end

            // State: FAULT
            // An early press occurred. Show fault. Wait for Start to restart.
            ST_FAULT: begin
                fault_signal = 1'b1;
                if (start_pulse) begin
                    next_state = ST_PREPARE;
                end
            end

            default: begin
                next_state = ST_IDLE;
            end
        endcase
    end

endmodule
