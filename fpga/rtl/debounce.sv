`timescale 1ns/1ps

module debounce #(
    parameter int CLK_HZ = 100_000_000,
    parameter int DEBOUNCE_MS =20
)(
    input logic clk,
    input logic rst,
    input logic noisy_in,
    output logic clean_out
    );
    
    localparam int COUNT_MAX = (CLK_HZ / 1000) * DEBOUNCE_MS;
    localparam int COUNT_W = $clog2(COUNT_MAX + 1);
    
    logic [COUNT_W-1:0] count;
    logic stable_sample;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin 
            clean_out <= 1'b0;
            stable_sample <= 1'b0;
            count <= '0;
        end else begin
            if (noisy_in == stable_sample) begin
                if (count <= COUNT_MAX[COUNT_W-1:0]) begin
                    count <= count + 1'b1;
                end else begin
                    clean_out <= stable_sample;
                end
            end else begin
                stable_sample <= noisy_in;
                count <= '0;
            end
        end
    end
endmodule