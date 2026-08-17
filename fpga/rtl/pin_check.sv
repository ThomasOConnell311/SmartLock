`timescale 1ns/1ps

module pin_check #(
    parameter logic [15:0] STORED_PIN = {4'd1, 4'd2, 4'd3, 4'd4}
)(
    input  logic clk,
    input  logic rst,

    input  logic [3:0] key_code,
    input  logic key_valid,

    output logic pin_ok,
    output logic pin_bad,
    output logic [1:0] digit_count_debug
);

    logic [15:0] entered_pin;
    logic [1:0] digit_count;

    logic key_valid_d;
    logic key_press;

    assign digit_count_debug = digit_count;
    assign key_press = key_valid & ~key_valid_d;

    function automatic logic is_digit(input logic [3:0] k);
        is_digit = (k <= 4'd9);
    endfunction

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            key_valid_d <= 1'b0;
        end else begin
            key_valid_d <= key_valid;
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            entered_pin <= 16'd0;
            digit_count <= 2'd0;
            pin_ok <= 1'b0;
            pin_bad <= 1'b0;
        end else begin
            pin_ok <= 1'b0;
            pin_bad <= 1'b0;

            if (key_press) begin
                if (key_code == 4'd14) begin
                    entered_pin <= 16'd0;
                    digit_count <= 2'd0;
                end else if (key_code != 4'd15 && is_digit(key_code)) begin
                    if (digit_count == 2'd0) begin
                        entered_pin[15:12] <= key_code;
                        digit_count <= 2'd1;
                    end else if (digit_count == 2'd1) begin
                        entered_pin[11:8] <= key_code;
                        digit_count <= 2'd2;
                    end else if (digit_count == 2'd2) begin
                        entered_pin[7:4] <= key_code;
                        digit_count <= 2'd3;
                    end else begin
                        if ({entered_pin[15:4], key_code} == STORED_PIN) begin
                            pin_ok <= 1'b1;
                        end else begin
                            pin_bad <= 1'b1;
                        end

                        entered_pin <= 16'd0;
                        digit_count <= 2'd0;
                    end
                end
            end
        end
    end

endmodule