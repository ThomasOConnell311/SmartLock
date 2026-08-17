`timescale 1ns/1ps

module top_smart_lock #(
    parameter int CLK_HZ = 100_000_000,
    parameter int BAUD = 115200
)(
    input logic clk,
    input logic btnC,

    input logic uart_rx_from_esp32,
    output logic uart_tx_to_esp32,

    output logic servo_pwm_out,

    input logic [3:0] keypad_rows,
    output logic [3:0] keypad_cols,

    output logic [15:0] led
);

    logic rst;
    assign rst = btnC;

    logic [7:0] rx_byte;
    logic rx_valid;

    uart_rx #(
        .CLK_HZ(CLK_HZ),
        .BAUD(BAUD)
    ) u_uart_rx (
        .clk(clk),
        .rst(rst),
        .rx(uart_rx_from_esp32),
        .data_out(rx_byte),
        .data_valid(rx_valid)
    );

    logic cmd_unlock;
    logic cmd_lock;
    logic cmd_face_ok;
    logic cmd_face_bad;
    logic cmd_status;
    logic cmd_unknown;

    command_parser u_command_parser (
        .clk(clk),
        .rst(rst),
        .rx_byte(rx_byte),
        .rx_valid(rx_valid),
        .cmd_unlock(cmd_unlock),
        .cmd_lock(cmd_lock),
        .cmd_face_ok(cmd_face_ok),
        .cmd_face_bad(cmd_face_bad),
        .cmd_status(cmd_status),
        .cmd_unknown(cmd_unknown)
    );

    logic [3:0] key_code;
    logic key_valid;
    logic key_down;

    keypad #(
        .CLK_HZ(CLK_HZ),
        .SCAN_HZ(1000)
    ) u_keypad (
        .clk(clk),
        .rst(rst),
        .rows(keypad_rows),
        .cols(keypad_cols),
        .key_code(key_code),
        .key_valid(key_valid),
        .key_down(key_down)
    );

    logic pin_ok;
    logic pin_bad;
    logic [1:0] digit_count_debug;

    pin_check #(
        .STORED_PIN({4'd1, 4'd2, 4'd3, 4'd4})
    ) u_pin_check (
        .clk(clk),
        .rst(rst),
        .key_code(key_code),
        .key_valid(key_valid),
        .pin_ok(pin_ok),
        .pin_bad(pin_bad),
        .digit_count_debug(digit_count_debug)
    );

    logic servo_unlock_position;

    logic send_locked;
    logic send_unlocked;
    logic send_granted;
    logic send_denied;
    logic send_err;

    logic [3:0] state_debug;

    access_fsm #(
        .CLK_HZ(CLK_HZ),
        .UNLOCK_SECONDS(5),
        .DENIED_SECONDS(2)
    ) u_access_fsm (
        .clk(clk),
        .rst(rst),

        .cmd_unlock(cmd_unlock),
        .cmd_lock(cmd_lock),
        .cmd_face_ok(cmd_face_ok),
        .cmd_face_bad(cmd_face_bad),
        .cmd_status(cmd_status),
        .cmd_unknown(cmd_unknown),

        .pin_ok(pin_ok),
        .pin_bad(pin_bad),

        .servo_unlock_position(servo_unlock_position),

        .send_locked(send_locked),
        .send_unlocked(send_unlocked),
        .send_granted(send_granted),
        .send_denied(send_denied),
        .send_err(send_err),

        .state_debug(state_debug)
    );

    servo_pwm #(
        .CLK_HZ(CLK_HZ),
        .PERIOD_US(20_000),
        .LOCK_PULSE_US(1_000),
        .UNLOCK_PULSE_US(2_000)
    ) u_servo_pwm (
        .clk(clk),
        .rst(rst),
        .unlock_position(servo_unlock_position),
        .pwm(servo_pwm_out)
    );

    uart_tx_string #(
        .CLK_HZ(CLK_HZ),
        .BAUD(BAUD)
    ) u_uart_tx_string (
        .clk(clk),
        .rst(rst),

        .send_locked(send_locked),
        .send_unlocked(send_unlocked),
        .send_granted(send_granted),
        .send_denied(send_denied),
        .send_err(send_err),

        .tx(uart_tx_to_esp32),
        .busy()
    );

   //assign led[3:0] = state_debug;
   //assign led[4] = servo_unlock_position;
   //assign led[5] = rx_valid;
   //assign led[6] = cmd_unlock;
   //assign led[7] = cmd_lock;
   //assign led[8] = cmd_face_ok;
   //assign led[9] = cmd_face_bad;
   //assign led[10] = pin_ok;
   //assign led[11] = pin_bad;
   //assign led[13:12] = digit_count_debug;
   //assign led[15:14] = 2'b00;
   
   //DEBUGGING FOR CORRECT KEY PRESSES
   assign led[3:0] = key_code;
   assign led[4] = key_valid;
   assign led[5] = key_down;
   assign led[8:6] = 3'b000;
   assign led[10:9] = digit_count_debug;
   assign led[11] = pin_ok;
   assign led[12] = pin_bad;
   assign led[15:13] = 3'b000;

endmodule