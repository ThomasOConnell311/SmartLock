`timescale 1ns/1ps

module uart_tx_string #(
    parameter int CLK_HZ = 100_000_000,
    parameter int BAUD   = 115200
)(
    input  logic clk,
    input  logic rst,

    input  logic send_locked,
    input  logic send_unlocked,
    input  logic send_granted,
    input  logic send_denied,
    input  logic send_err,

    output logic tx,
    output logic busy
);

    typedef enum logic [2:0] {
        S_IDLE,
        S_LOAD,
        S_SEND,
        S_WAIT,
        S_DONE
    } state_t;

    typedef enum logic [2:0] {
        MSG_NONE,
        MSG_LOCKED,
        MSG_UNLOCKED,
        MSG_GRANTED,
        MSG_DENIED,
        MSG_ERR
    } msg_t;

    state_t state;
    msg_t msg;

    logic [4:0] idx;
    logic [4:0] msg_len;
    logic [7:0] char_out;

    logic tx_start;
    logic tx_busy;
    logic tx_done;

    uart_tx #(
        .CLK_HZ(CLK_HZ),
        .BAUD(BAUD)
    ) u_tx (
        .clk(clk),
        .rst(rst),
        .start(tx_start),
        .data_in(char_out),
        .tx(tx),
        .busy(tx_busy),
        .done(tx_done)
    );

    assign busy = (state != S_IDLE);

    function automatic [4:0] length_for_msg(input msg_t m);
        case (m)
            MSG_LOCKED: length_for_msg = 5'd7;
            MSG_UNLOCKED: length_for_msg = 5'd9;
            MSG_GRANTED: length_for_msg = 5'd8;
            MSG_DENIED: length_for_msg = 5'd7;
            MSG_ERR: length_for_msg = 5'd4;
            default: length_for_msg = 5'd0;
        endcase
    endfunction

    function automatic [7:0] char_for_msg(input msg_t m, input [4:0] i);
        begin
            char_for_msg = 8'h00;

            case (m)
                MSG_LOCKED: begin
                    case (i)
                        0: char_for_msg = "L";
                        1: char_for_msg = "O";
                        2: char_for_msg = "C";
                        3: char_for_msg = "K";
                        4: char_for_msg = "E";
                        5: char_for_msg = "D";
                        6: char_for_msg = 8'h0A;
                    endcase
                end

                MSG_UNLOCKED: begin
                    case (i)
                        0: char_for_msg = "U";
                        1: char_for_msg = "N";
                        2: char_for_msg = "L";
                        3: char_for_msg = "O";
                        4: char_for_msg = "C";
                        5: char_for_msg = "K";
                        6: char_for_msg = "E";
                        7: char_for_msg = "D";
                        8: char_for_msg = 8'h0A;
                    endcase
                end

                MSG_GRANTED: begin
                    case (i)
                        0: char_for_msg = "G";
                        1: char_for_msg = "R";
                        2: char_for_msg = "A";
                        3: char_for_msg = "N";
                        4: char_for_msg = "T";
                        5: char_for_msg = "E";
                        6: char_for_msg = "D";
                        7: char_for_msg = 8'h0A;
                    endcase
                end

                MSG_DENIED: begin
                    case (i)
                        0: char_for_msg = "D";
                        1: char_for_msg = "E";
                        2: char_for_msg = "N";
                        3: char_for_msg = "I";
                        4: char_for_msg = "E";
                        5: char_for_msg = "D";
                        6: char_for_msg = 8'h0A;
                    endcase
                end

                MSG_ERR: begin
                    case (i)
                        0: char_for_msg = "E";
                        1: char_for_msg = "R";
                        2: char_for_msg = "R";
                        3: char_for_msg = 8'h0A;
                    endcase
                end
            endcase
        end
    endfunction

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_IDLE;
            msg <= MSG_NONE;
            idx <= 5'd0;
            msg_len <= 5'd0;
            char_out <= 8'd0;
            tx_start <= 1'b0;
        end else begin
            tx_start <= 1'b0;

            case (state)
                S_IDLE: begin
                    idx <= 5'd0;

                    if (send_locked) begin
                        msg <= MSG_LOCKED;
                        msg_len <= length_for_msg(MSG_LOCKED);
                        state <= S_LOAD;
                    end else if (send_unlocked) begin
                        msg <= MSG_UNLOCKED;
                        msg_len <= length_for_msg(MSG_UNLOCKED);
                        state <= S_LOAD;
                    end else if (send_granted) begin
                        msg <= MSG_GRANTED;
                        msg_len <= length_for_msg(MSG_GRANTED);
                        state <= S_LOAD;
                    end else if (send_denied) begin
                        msg <= MSG_DENIED;
                        msg_len <= length_for_msg(MSG_DENIED);
                        state <= S_LOAD;
                    end else if (send_err) begin
                        msg <= MSG_ERR;
                        msg_len <= length_for_msg(MSG_ERR);
                        state <= S_LOAD;
                    end
                end

                S_LOAD: begin
                    if (!tx_busy) begin
                        char_out <= char_for_msg(msg, idx);
                        tx_start <= 1'b1;
                        state <= S_SEND;
                    end
                end

                S_SEND: begin
                    state <= S_WAIT;
                end

                S_WAIT: begin
                    if (tx_done) begin
                        if (idx == msg_len - 1'b1) begin
                            state <= S_DONE;
                        end else begin
                            idx <= idx + 1'b1;
                            state <= S_LOAD;
                        end
                    end
                end

                S_DONE: begin
                    state <= S_IDLE;
                end

                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end

endmodule