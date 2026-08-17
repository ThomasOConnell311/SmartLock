`timescale 1ns/1ps

module uart_tx #(
    parameter int CLK_HZ = 100_000_000,
    parameter int BAUD = 115200
)(
    input logic clk,
    input logic rst,
    input logic start,
    input logic [7:0] data_in,
    output logic tx,
    output logic busy,
    output logic done
);

    localparam int CLKS_PER_BIT = CLK_HZ / BAUD;
    localparam int CNT_W = $clog2(CLKS_PER_BIT + 1);

    typedef enum logic [2:0] {
        IDLE,
        START_BIT,
        DATA_BITS,
        STOP_BIT,
        CLEANUP
    } state_t;

    state_t state;

    logic [CNT_W-1:0] clk_count;
    logic [2:0] bit_idx;
    logic [7:0] tx_shift;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            tx <= 1'b1;
            busy <= 1'b0;
            done <= 1'b0;
            clk_count <= '0;
            bit_idx <= 3'd0;
            tx_shift <= 8'd0;
        end else begin
            done <= 1'b0;

            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    busy <= 1'b0;
                    clk_count <= '0;
                    bit_idx <= 3'd0;

                    if (start) begin
                        busy <= 1'b1;
                        tx_shift <= data_in;
                        state <= START_BIT;
                    end
                end

                START_BIT: begin
                    tx <= 1'b0;
                    busy <= 1'b1;

                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= '0;
                        state <= DATA_BITS;
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA_BITS: begin
                    tx <= tx_shift[bit_idx];
                    busy <= 1'b1;

                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= '0;

                        if (bit_idx == 3'd7) begin
                            bit_idx <= 3'd0;
                            state <= STOP_BIT;
                        end else begin
                            bit_idx <= bit_idx + 1'b1;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP_BIT: begin
                    tx <= 1'b1;
                    busy <= 1'b1;

                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= '0;
                        state <= CLEANUP;
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                CLEANUP: begin
                    tx   <= 1'b1;
                    busy <= 1'b0;
                    done <= 1'b1;
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
