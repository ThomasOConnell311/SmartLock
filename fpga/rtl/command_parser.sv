`timescale 1ns/1ps

module command_parser (
    input logic clk,
    input logic rst,

    input logic [7:0] rx_byte,
    input logic rx_valid,

    output logic cmd_unlock,
    output logic cmd_lock,
    output logic cmd_face_ok,
    output logic cmd_face_bad,
    output logic cmd_status,
    output logic cmd_unknown
);

    logic [7:0] buffer [0:15];
    logic [4:0] idx;

    function automatic logic is_newline(input [7:0] c);
        is_newline = (c == 8'h0A) || (c == 8'h0D);
    endfunction

    function automatic logic match_unlock();
        match_unlock = (idx == 6) &&
                       (buffer[0] == "U") &&
                       (buffer[1] == "N") &&
                       (buffer[2] == "L") &&
                       (buffer[3] == "O") &&
                       (buffer[4] == "C") &&
                       (buffer[5] == "K");
    endfunction

    function automatic logic match_lock();
        match_lock = (idx == 4) &&
                     (buffer[0] == "L") &&
                     (buffer[1] == "O") &&
                     (buffer[2] == "C") &&
                     (buffer[3] == "K");
    endfunction

    function automatic logic match_face_ok();
        match_face_ok = (idx == 7) &&
                        (buffer[0] == "F") &&
                        (buffer[1] == "A") &&
                        (buffer[2] == "C") &&
                        (buffer[3] == "E") &&
                        (buffer[4] == "_") &&
                        (buffer[5] == "O") &&
                        (buffer[6] == "K");
    endfunction

    function automatic logic match_face_bad();
        match_face_bad = (idx == 8) &&
                         (buffer[0] == "F") &&
                         (buffer[1] == "A") &&
                         (buffer[2] == "C") &&
                         (buffer[3] == "E") &&
                         (buffer[4] == "_") &&
                         (buffer[5] == "B") &&
                         (buffer[6] == "A") &&
                         (buffer[7] == "D");
    endfunction

    function automatic logic match_status();
        match_status = (idx == 6) &&
                       (buffer[0] == "S") &&
                       (buffer[1] == "T") &&
                       (buffer[2] == "A") &&
                       (buffer[3] == "T") &&
                       (buffer[4] == "U") &&
                       (buffer[5] == "S");
    endfunction

    integer k;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            idx          <= 5'd0;
            cmd_unlock   <= 1'b0;
            cmd_lock     <= 1'b0;
            cmd_face_ok  <= 1'b0;
            cmd_face_bad <= 1'b0;
            cmd_status   <= 1'b0;
            cmd_unknown  <= 1'b0;

            for (k = 0; k < 16; k = k + 1) begin
                buffer[k] <= 8'd0;
            end
        end else begin
            cmd_unlock   <= 1'b0;
            cmd_lock     <= 1'b0;
            cmd_face_ok  <= 1'b0;
            cmd_face_bad <= 1'b0;
            cmd_status   <= 1'b0;
            cmd_unknown  <= 1'b0;

            if (rx_valid) begin
                if (is_newline(rx_byte)) begin
                    if (idx != 0) begin
                        if (match_unlock()) begin
                            cmd_unlock <= 1'b1;
                        end else if (match_lock()) begin
                            cmd_lock <= 1'b1;
                        end else if (match_face_ok()) begin
                            cmd_face_ok <= 1'b1;
                        end else if (match_face_bad()) begin
                            cmd_face_bad <= 1'b1;
                        end else if (match_status()) begin
                            cmd_status <= 1'b1;
                        end else begin
                            cmd_unknown <= 1'b1;
                        end
                    end

                    idx <= 5'd0;
                end else begin
                    if (idx < 16) begin
                        buffer[idx] <= rx_byte;
                        idx <= idx + 1'b1;
                    end else begin
                        idx <= 5'd0;
                        cmd_unknown <= 1'b1;
                    end
                end
            end
        end
    end

endmodule