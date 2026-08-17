`timescale 1ns/1ps

module keypad #(
    parameter int CLK_HZ = 100_000_000,
    parameter int SCAN_HZ = 1000
)(
    input  logic clk,
    input  logic rst,

    input  logic [3:0] rows,
    output logic [3:0] cols,

    output logic [3:0] key_code,
    output logic key_valid,
    output logic key_down
);

    localparam int SCAN_TICKS = CLK_HZ / SCAN_HZ;
    localparam int CNT_W = $clog2(SCAN_TICKS + 1);

    logic [CNT_W-1:0] scan_count;
    logic [1:0] col_idx;
    logic [1:0] sampled_col_idx;
    logic [3:0] rows_sampled;

    logic key_present_raw;
    logic [3:0] key_code_raw;

    always_comb begin
        cols = 4'b1111;
        cols[col_idx] = 1'b0;
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            scan_count <= '0;
            col_idx <= 2'd0;
            sampled_col_idx <= 2'd0;
            rows_sampled <= 4'hF;
        end else begin
            if (scan_count == SCAN_TICKS - 1) begin
                scan_count <= '0;
                rows_sampled <= rows;
                sampled_col_idx <= col_idx;
                col_idx <= col_idx + 1'b1;
            end else begin
                scan_count <= scan_count + 1'b1;
            end
        end
    end

    always_comb begin
        key_present_raw = 1'b0;
        key_code_raw = 4'hF;

        if (rows_sampled != 4'hF) begin
            key_present_raw = 1'b1;

            case ({sampled_col_idx, rows_sampled})
                {2'd0, 4'b1110}: key_code_raw = 4'd1;
                {2'd0, 4'b1101}: key_code_raw = 4'd4;
                {2'd0, 4'b1011}: key_code_raw = 4'd7;
                {2'd0, 4'b0111}: key_code_raw = 4'd14; // *

                {2'd1, 4'b1110}: key_code_raw = 4'd2;
                {2'd1, 4'b1101}: key_code_raw = 4'd5;
                {2'd1, 4'b1011}: key_code_raw = 4'd8;
                {2'd1, 4'b0111}: key_code_raw = 4'd0;

                {2'd2, 4'b1110}: key_code_raw = 4'd3;
                {2'd2, 4'b1101}: key_code_raw = 4'd6;
                {2'd2, 4'b1011}: key_code_raw = 4'd9;
                {2'd2, 4'b0111}: key_code_raw = 4'd15; // #

                {2'd3, 4'b1110}: key_code_raw = 4'd10; // A
                {2'd3, 4'b1101}: key_code_raw = 4'd11; // B
                {2'd3, 4'b1011}: key_code_raw = 4'd12; // C
                {2'd3, 4'b0111}: key_code_raw = 4'd13; // D

                default: begin
                    key_present_raw = 1'b0;
                    key_code_raw = 4'hF;
                end
            endcase
        end
    end

    logic key_was_down;
    logic [3:0] key_latched;
    logic [19:0] valid_hold_count;

    localparam int VALID_HOLD_TICKS = 1_000_000; // about 10 ms at 100 MHz

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            key_code <= 4'hF;
            key_latched <= 4'hF;
            key_valid <= 1'b0;
            key_down <= 1'b0;
            key_was_down <= 1'b0;
            valid_hold_count <= '0;
        end else begin
            key_down <= key_present_raw;

            // Default: count down visible key_valid pulse
            if (valid_hold_count != 0) begin
                valid_hold_count <= valid_hold_count - 1'b1;
                key_valid <= 1'b1;
            end else begin
                key_valid <= 1'b0;
            end

            // New physical key press
            if (key_present_raw && !key_was_down) begin
                key_code <= key_code_raw;
                key_latched <= key_code_raw;
                key_valid <= 1'b1;
                valid_hold_count <= VALID_HOLD_TICKS[19:0];
                key_was_down <= 1'b1;
            end

            // Release detected
            if (!key_present_raw) begin
                key_was_down <= 1'b0;
            end
        end
    end
endmodule