`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 06:23:15 PM
// Design Name: 
// Module Name: tb_encoder_5b6b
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

module tb_encoder_5b6b;

    reg [4:0] data_in;
    reg rd_in;

    wire [5:0] code_out;
    wire rd_out;

    reg [5:0] expected_code;
    reg expected_rd;

    integer i, j, k;
    integer ones_count;
    integer errors;

    encoder_5b6b uut (
        .data_in(data_in),
        .rd_in(rd_in),
        .code_out(code_out),
        .rd_out(rd_out)
    );

    function [5:0] reference_code;
        input [4:0] din;
        input rd;
        begin
            case (din)
                0:  reference_code = rd ? 6'b011000 : 6'b100111;
                1:  reference_code = rd ? 6'b100010 : 6'b011101;
                2:  reference_code = rd ? 6'b010010 : 6'b101101;
                3:  reference_code = 6'b110001;
                4:  reference_code = rd ? 6'b001010 : 6'b110101;
                5:  reference_code = 6'b101001;
                6:  reference_code = 6'b011001;
                7:  reference_code = rd ? 6'b000111 : 6'b111000;
                8:  reference_code = rd ? 6'b000110 : 6'b111001;
                9:  reference_code = 6'b100101;
                10: reference_code = 6'b010101;
                11: reference_code = 6'b110100;
                12: reference_code = 6'b001101;
                13: reference_code = 6'b101100;
                14: reference_code = 6'b011100;
                15: reference_code = rd ? 6'b101000 : 6'b010111;
                16: reference_code = rd ? 6'b100100 : 6'b011011;
                17: reference_code = 6'b100011;
                18: reference_code = 6'b010011;
                19: reference_code = 6'b110010;
                20: reference_code = 6'b001011;
                21: reference_code = 6'b101010;
                22: reference_code = 6'b011010;
                23: reference_code = rd ? 6'b000101 : 6'b111010;
                24: reference_code = rd ? 6'b001100 : 6'b110011;
                25: reference_code = 6'b100110;
                26: reference_code = 6'b010110;
                27: reference_code = rd ? 6'b001001 : 6'b110110;
                28: reference_code = 6'b001110;
                29: reference_code = rd ? 6'b010001 : 6'b101110;
                30: reference_code = rd ? 6'b100001 : 6'b011110;
                31: reference_code = rd ? 6'b010100 : 6'b101011;
                default: reference_code = 6'b000000;
            endcase
        end
    endfunction

    initial begin
        errors = 0;

        $display("Starting 5b/6b test");

        for (i = 0; i < 32; i = i + 1) begin
            for (j = 0; j < 2; j = j + 1) begin

                data_in = i;
                rd_in = j;

                #10;

                expected_code = reference_code(data_in, rd_in);

                ones_count = 0;
                for (k = 0; k < 6; k = k + 1)
                    if (expected_code[k] == 1'b1)
                        ones_count = ones_count + 1;

                expected_rd = rd_in;

                if (ones_count > 3)
                    expected_rd = 1'b1;
                else if (ones_count < 3)
                    expected_rd = 1'b0;

                if ((code_out !== expected_code) ||
                    (rd_out !== expected_rd)) begin

                    errors = errors + 1;
                    $display("FAIL Input=%b RD=%b Expected=%b/%b Actual=%b/%b",
                             data_in, rd_in, expected_code, expected_rd,
                             code_out, rd_out);
                end
            end
        end

        $display("------------------------------");

        if (errors == 0)
            $display("ALL 64 TESTS PASSED!");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule
