`timescale 1ns/1ps

module servo_pwm #(
    parameter int CLK_HZ = 100_000_000,
    parameter int PERIOD_US = 20_000,
    parameter int LOCK_PULSE_US = 1_000,
    parameter int UNLOCK_PULSE_US = 2_000
)(
    input  logic clk,
    input  logic rst,
    input  logic unlock_position,
    output logic pwm
);

    localparam int TICKS_PER_US = CLK_HZ / 1_000_000;
    localparam int PERIOD_TICKS = PERIOD_US * TICKS_PER_US;
    localparam int LOCK_TICKS   = LOCK_PULSE_US * TICKS_PER_US;
    localparam int UNLOCK_TICKS = UNLOCK_PULSE_US * TICKS_PER_US;
    localparam int CNT_W        = $clog2(PERIOD_TICKS);

    logic [CNT_W-1:0] count;
    logic [CNT_W-1:0] high_ticks;

    assign high_ticks = unlock_position ? UNLOCK_TICKS[CNT_W-1:0] : LOCK_TICKS[CNT_W-1:0];

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= '0;
            pwm   <= 1'b0;
        end else begin
            if (count == PERIOD_TICKS-1) begin
                count <= '0;
            end else begin
                count <= count + 1'b1;
            end

            pwm <= (count < high_ticks);
        end
    end

endmodule