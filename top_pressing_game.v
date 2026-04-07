`timescale 1ns / 1ps

// ============================================================================
// Module: top_pressing_game
// 
// Description:
//   Top-level module for the Pressing Game project.
//   Instantiates all sub-modules and connects them. Provides parameters to
//   allow testbenches to speed up simulation times.
// ============================================================================
module top_pressing_game #(
    parameter SYS_CLOCK_FREQ    = 100_000_000,
    parameter DEBOUNCE_THRESH   = 1_000_000, // Roughly 10ms at 100MHz
    parameter MIN_DELAY_CYCLES  = 100_000_000,
    parameter DELAY_RANGE_CYCLES= 200_000_000
)(
    input  wire clk,         // Main 100MHz clock
    input  wire rst_btn,     // Async or Sync Reset button
    input  wire start_btn,   // Button to start round
    input  wire [3:0] p_btn, // Player buttons: {P4, P3, P2, P1}

    output wire [3:0] anode_out, // 7-Segment Anodes
    output wire [6:0] seg_out,   // 7-Segment Cathodes

    output wire go_led,          // Illuminates when valid press is allowed
    output wire fault_led,       // Illuminates on early press
    output wire [3:0] winner_led // Illuminates corresponding winner
);

    // ------------------------------------------------------------------------
    // Internal Signals
    // ------------------------------------------------------------------------
    wire tick_1khz, tick_500hz;
    wire start_pulse;
    wire [3:0] p_pulses;

    wire delay_done, load_delay, delay_en;
    wire timer_en, rst_timer;
    wire [31:0] reaction_time_val;
    
    wire press_detected, rst_winner;
    wire [1:0] winner_id;
    
    wire update_score;
    wire [3:0] score_p1, score_p2, score_p3, score_p4;
    wire winner_led_en;

    // We make rst synchronous to the clock domain
    reg rst_sync;
    always @(posedge clk) rst_sync <= rst_btn;

    // ------------------------------------------------------------------------
    // 1. Clock Divider
    // ------------------------------------------------------------------------
    clock_divider #(
        .CLK_FREQ(SYS_CLOCK_FREQ)
    ) clk_div_inst (
        .clk(clk),
        .rst(rst_sync),
        .tick_1khz(tick_1khz),
        .tick_500hz(tick_500hz)
    );

    // ------------------------------------------------------------------------
    // 2. Button Debouncers
    // ------------------------------------------------------------------------
    button_sync_debounce #(
        .THRESHOLD(DEBOUNCE_THRESH)
    ) start_debouncer (
        .clk(clk),
        .rst(rst_sync),
        .btn_in(start_btn),
        .btn_pulse(start_pulse)
    );

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : player_debounce
            button_sync_debounce #(
                .THRESHOLD(DEBOUNCE_THRESH)
            ) p_debouncer (
                .clk(clk),
                .rst(rst_sync),
                .btn_in(p_btn[i]),
                .btn_pulse(p_pulses[i])
            );
        end
    endgenerate

    // ------------------------------------------------------------------------
    // 3. Delay Generator
    // ------------------------------------------------------------------------
    round_delay_generator #(
        .MIN_DELAY(MIN_DELAY_CYCLES),
        .DELAY_RANGE(DELAY_RANGE_CYCLES)
    ) delay_gen_inst (
        .clk(clk),
        .rst(rst_sync),
        .load_delay(load_delay),
        .timer_en(delay_en),
        .delay_done(delay_done)
    );

    // ------------------------------------------------------------------------
    // 4. Reaction Timer
    // ------------------------------------------------------------------------
    reaction_timer timer_inst (
        .clk(clk),
        .rst(rst_sync),
        .rst_timer(rst_timer),
        .timer_en(timer_en),
        .time_count(reaction_time_val)
    );

    // ------------------------------------------------------------------------
    // 5. Winner Detector
    // ------------------------------------------------------------------------
    winner_detector winner_det_inst (
        .clk(clk),
        .rst(rst_sync),
        .rst_winner(rst_winner),
        .btn_pulses(p_pulses),
        .winner_id(winner_id),
        .press_detected(press_detected)
    );

    // ------------------------------------------------------------------------
    // 6. Score Manager
    // ------------------------------------------------------------------------
    score_manager score_mgr_inst (
        .clk(clk),
        .rst(rst_sync),
        .update_score(update_score),
        .winner_id(winner_id),
        .score_p1(score_p1),
        .score_p2(score_p2),
        .score_p3(score_p3),
        .score_p4(score_p4)
    );

    // ------------------------------------------------------------------------
    // 7. Display Controller
    // ------------------------------------------------------------------------
    display_controller disp_ctrl_inst (
        .clk(clk),
        .rst(rst_sync),
        .tick_500hz(tick_500hz),
        .score_p1(score_p1),
        .score_p2(score_p2),
        .score_p3(score_p3),
        .score_p4(score_p4),
        .anode(anode_out),
        .segment(seg_out)
    );

    // ------------------------------------------------------------------------
    // 8. Game FSM
    // ------------------------------------------------------------------------
    game_fsm fsm_inst (
        .clk(clk),
        .rst(rst_sync),
        .start_pulse(start_pulse),
        .btn_pulses(p_pulses),
        .delay_done(delay_done),
        .load_delay(load_delay),
        .delay_en(delay_en),
        .timer_en(timer_en),
        .rst_timer(rst_timer),
        .press_detected(press_detected),
        .rst_winner(rst_winner),
        .update_score(update_score),
        .go_signal(go_led),
        .fault_signal(fault_led),
        .winner_led_en(winner_led_en)
    );

    // ------------------------------------------------------------------------
    // 9. Winner Output Logic
    // ------------------------------------------------------------------------
    // Demultiplex the winner ID onto 4 LEDs if enabled
    assign winner_led[0] = (winner_led_en && (winner_id == 2'b00)) ? 1'b1 : 1'b0;
    assign winner_led[1] = (winner_led_en && (winner_id == 2'b01)) ? 1'b1 : 1'b0;
    assign winner_led[2] = (winner_led_en && (winner_id == 2'b10)) ? 1'b1 : 1'b0;
    assign winner_led[3] = (winner_led_en && (winner_id == 2'b11)) ? 1'b1 : 1'b0;

endmodule
