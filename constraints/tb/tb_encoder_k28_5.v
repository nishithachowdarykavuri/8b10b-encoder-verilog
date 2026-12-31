`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/05/2026 05:29:25 PM
// Design Name: 
// Module Name: tb_encoder_k28_5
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

module tb_encoder_k28_5;

reg [7:0] data_in;
reg rd_in;

wire [9:0] code_out;
wire rd_out;
wire valid_k;

integer pass_count;
integer fail_count;

encoder_kchar uut (
    .data_in(data_in),
    .rd_in(rd_in),
    .code_out(code_out),
    .rd_out(rd_out),
    .valid_k(valid_k)
);

task check_case;
    input [7:0] din;
    input rd;
    input [9:0] expected_code;
    input expected_valid;

    integer ones;
    integer j;
    reg expected_rd;

    begin
        data_in = din;
        rd_in = rd;
        ones = 0;

        #10;

        for (j = 0; j < 10; j = j + 1)
            if (expected_code[j])
                ones = ones + 1;

        expected_rd = rd;

        if (expected_valid) begin
            if (ones > 5)
                expected_rd = 1'b1;
            else if (ones < 5)
                expected_rd = 1'b0;
        end

        if ((code_out === expected_code) &&
            (rd_out === expected_rd) &&
            (valid_k === expected_valid)) begin
            pass_count = pass_count + 1;
        end
        else begin
            fail_count = fail_count + 1;
            $display("FAIL: Data=%h RD=%b Output=%b Expected=%b",
                     din, rd, code_out, expected_code);
        end
    end
endtask

initial begin

    pass_count = 0;
    fail_count = 0;

    // K28.0 to K28.7

    check_case(8'h1C,0,10'b0011110100,1);
    check_case(8'h1C,1,10'b1100001011,1);

    check_case(8'h3C,0,10'b0011111001,1);
    check_case(8'h3C,1,10'b1100000110,1);

    check_case(8'h5C,0,10'b0011110101,1);
    check_case(8'h5C,1,10'b1100001010,1);

    check_case(8'h7C,0,10'b0011110011,1);
    check_case(8'h7C,1,10'b1100001100,1);

    check_case(8'h9C,0,10'b0011110010,1);
    check_case(8'h9C,1,10'b1100001101,1);

    check_case(8'hBC,0,10'b0011111010,1);
    check_case(8'hBC,1,10'b1100000101,1);

    check_case(8'hDC,0,10'b0011110110,1);
    check_case(8'hDC,1,10'b1100001001,1);

    check_case(8'hFC,0,10'b0011111000,1);
    check_case(8'hFC,1,10'b1100000111,1);

    // K23.7, K27.7, K29.7, K30.7

    check_case(8'hF7,0,10'b1110101000,1);
    check_case(8'hF7,1,10'b0001010111,1);

    check_case(8'hFB,0,10'b1101101000,1);
    check_case(8'hFB,1,10'b0010010111,1);

    check_case(8'hFD,0,10'b1011101000,1);
    check_case(8'hFD,1,10'b0100010111,1);

    check_case(8'hFE,0,10'b0111101000,1);
    check_case(8'hFE,1,10'b1000010111,1);

    // Invalid K characters

    check_case(8'h00,0,10'b0000000000,0);
    check_case(8'hAA,1,10'b0000000000,0);

    $display("--------------------------------");
    $display("K CHARACTER TEST RESULTS");
    $display("PASS = %0d", pass_count);
    $display("FAIL = %0d", fail_count);
    $display("--------------------------------");

    $finish;

end

endmodule