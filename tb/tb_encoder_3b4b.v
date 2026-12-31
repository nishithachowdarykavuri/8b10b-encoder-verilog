`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 07:09:02 PM
// Design Name: 
// Module Name: tb_encoder_3b4b
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



`timescale 1ns / 1ps

module tb_encoder_3b4b;

    reg [4:0] x;
    reg [2:0] y;
    reg rd_in;

    wire [3:0] code_out;
    wire rd_out;

    reg [3:0] expected_code;
    reg expected_rd;

    integer i;
    integer j;
    integer k;
    integer b;
    integer ones_count;
    integer errors;
    integer total_tests;

    encoder_3b4b uut (
        .x(x),
        .y(y),
        .rd_in(rd_in),
        .code_out(code_out),
        .rd_out(rd_out)
    );

    // Independent reference table
    function [3:0] reference_code;

        input [4:0] tx;
        input [2:0] ty;
        input trd;

        reg use_a7;

        begin

            use_a7 = 1'b0;

            if ((ty == 3'd7) &&
                ((!trd && (tx == 5'd17 ||
                           tx == 5'd18 ||
                           tx == 5'd20)) ||
                 (trd && (tx == 5'd11 ||
                          tx == 5'd13 ||
                          tx == 5'd14))))
                use_a7 = 1'b1;

            case (ty)

                3'd0: reference_code = trd ? 4'b0100 : 4'b1011;
                3'd1: reference_code = 4'b1001;
                3'd2: reference_code = 4'b0101;
                3'd3: reference_code = trd ? 4'b0011 : 4'b1100;
                3'd4: reference_code = trd ? 4'b0010 : 4'b1101;
                3'd5: reference_code = 4'b1010;
                3'd6: reference_code = 4'b0110;

                3'd7: begin
                    if (use_a7)
                        reference_code = trd ? 4'b1000 : 4'b0111;
                    else
                        reference_code = trd ? 4'b0001 : 4'b1110;
                end

                default: reference_code = 4'b0000;

            endcase

        end

    endfunction

    initial begin

        errors = 0;
        total_tests = 0;

        $display("--------------------------------");
        $display("3b/4b ENCODER TEST STARTED");
        $display("--------------------------------");

        for (i = 0; i < 32; i = i + 1) begin

            for (j = 0; j < 2; j = j + 1) begin

                for (k = 0; k < 8; k = k + 1) begin

                    x = i;
                    rd_in = j;
                    y = k;

                    #10;

                    expected_code = reference_code(x, y, rd_in);

                    ones_count = 0;

                    for (b = 0; b < 4; b = b + 1) begin
                        if (expected_code[b])
                            ones_count = ones_count + 1;
                    end

                    expected_rd = rd_in;

                    if (ones_count > 2)
                        expected_rd = 1'b1;
                    else if (ones_count < 2)
                        expected_rd = 1'b0;

                    total_tests = total_tests + 1;

                    if ((code_out !== expected_code) ||
                        (rd_out !== expected_rd)) begin

                        errors = errors + 1;

                        $display(
                            "FAIL X=%d Y=%d RD=%b EXPECTED=%b/%b ACTUAL=%b/%b",
                            x, y, rd_in,
                            expected_code, expected_rd,
                            code_out, rd_out
                        );

                    end

                end

            end

        end

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL %0d TESTS PASSED", total_tests);
        else
            $display("%0d TESTS FAILED OUT OF %0d",
                     errors, total_tests);

        $display("--------------------------------");

        $finish;

    end

endmodule