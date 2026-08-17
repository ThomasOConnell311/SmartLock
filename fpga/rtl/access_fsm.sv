`timescale 1ns/1ps

module access_fsm #(
    parameter int CLK_HZ = 100_000_000,
    parameter int UNLOCK_SECONDS = 5,
    parameter int DENIED_SECONDS = 2
)(
    input logic clk,
    input logic rst,

    input logic cmd_unlock,
    input logic cmd_lock,
    input logic cmd_face_ok,
    input logic cmd_face_bad,
    input logic cmd_status,
    input logic cmd_unknown,

    input logic pin_ok,
    input logic pin_bad,

    output logic servo_unlock_position,

    output logic send_locked,
    output logic send_unlocked,
    output logic send_granted,
    output logic send_denied,
    output logic send_err,

    output logic [3:0] state_debug
);

    typedef enum logic [3:0] {
        ST_LOCKED   = 4'd0,
        ST_UNLOCKED = 4'd1,
        ST_DENIED   = 4'd2
    } state_t;

    state_t state, next_state;

    localparam int UNLOCK_TICKS = CLK_HZ * UNLOCK_SECONDS;
    localparam int DENIED_TICKS = CLK_HZ * DENIED_SECONDS;
    localparam int TIMER_W = $clog2(UNLOCK_TICKS + 1);

    logic [TIMER_W-1:0] timer;
    logic timer_expired;

    assign state_debug = state;
    assign servo_unlock_position = (state == ST_UNLOCKED);

    always_comb begin
        timer_expired = 1'b0;

        case (state)
            ST_UNLOCKED:
                timer_expired = (timer >= UNLOCK_TICKS[TIMER_W-1:0]);

            ST_DENIED:
                timer_expired = (timer >= DENIED_TICKS[TIMER_W-1:0]);

            default:
                timer_expired = 1'b0;
        endcase
    end

    always_comb begin
        next_state = state;

        case (state)
            ST_LOCKED: begin
                if (cmd_unlock || cmd_face_ok || pin_ok) begin
                    next_state = ST_UNLOCKED;
                end else if (cmd_face_bad || pin_bad) begin
                    next_state = ST_DENIED;
                end
            end

            ST_UNLOCKED: begin
                if (cmd_lock) begin
                    next_state = ST_LOCKED;
                end else if (timer_expired) begin
                    next_state = ST_LOCKED;
                end
            end

            ST_DENIED: begin
                if (timer_expired) begin
                    next_state = ST_LOCKED;
                end
            end

            default: begin
                next_state = ST_LOCKED;
            end
        endcase
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= ST_LOCKED;
            timer <= '0;

            send_locked <= 1'b0;
            send_unlocked <= 1'b0;
            send_granted <= 1'b0;
            send_denied <= 1'b0;
            send_err <= 1'b0;
        end else begin
            send_locked <= 1'b0;
            send_unlocked <= 1'b0;
            send_granted <= 1'b0;
            send_denied <= 1'b0;
            send_err <= 1'b0;

            state <= next_state;

            if (next_state != state) begin
                timer <= '0;
            end else if (state == ST_UNLOCKED || state == ST_DENIED) begin
                timer <= timer + 1'b1;
            end else begin
                timer <= '0;
            end

            if (cmd_unknown) begin
                send_err <= 1'b1;
            end

            if (cmd_status) begin
                if (state == ST_UNLOCKED) begin
                    send_unlocked <= 1'b1;
                end else begin
                    send_locked <= 1'b1;
                end
            end

            if ((state == ST_LOCKED) && (next_state == ST_UNLOCKED)) begin
                send_granted <= 1'b1;
            end

            if ((state == ST_LOCKED) && (next_state == ST_DENIED)) begin
                send_denied <= 1'b1;
            end

            if ((state == ST_UNLOCKED) && (next_state == ST_LOCKED)) begin
                send_locked <= 1'b1;
            end
        end
    end

endmodule