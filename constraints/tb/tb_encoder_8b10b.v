`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 09:57:49 PM
// Design Name: 
// Module Name: tb_encoder_8b10b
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

module tb_encoder_8b10b;

reg [7:0] data_in;
reg rd_in;
reg is_k;

wire [9:0] code_out;
wire rd_out;
wire invalid_k;

integer pass_count;
integer fail_count;

wire [5:0] ref_6b;
wire [3:0] ref_4b;
wire ref_rd_mid;
wire ref_rd_out;
wire [9:0] ref_code;

encoder_8b10b uut (
    .data_in(data_in),
    .rd_in(rd_in),
    .is_k(is_k),
    .code_out(code_out),
    .rd_out(rd_out),
    .invalid_k(invalid_k)
);

// Reference data path for integration checking
encoder_5b6b ref_stage1 (
    .data_in(data_in[4:0]),
    .rd_in(rd_in),
    .code_out(ref_6b),
    .rd_out(ref_rd_mid)
);

encoder_3b4b ref_stage2 (
    .x(data_in[4:0]),
    .y(data_in[7:5]),
    .rd_in(ref_rd_mid),
    .code_out(ref_4b),
    .rd_out(ref_rd_out)
);

assign ref_code = {ref_6b, ref_4b};

// Normal data test
task check_data;
    input [7:0] din;
    input rd;

    begin
        data_in = din;
        rd_in = rd;
        is_k = 1'b0;
        #10;

        if ((code_out === ref_code) &&
            (rd_out === ref_rd_out) &&
            (invalid_k === 1'b0))
            pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("DATA FAIL: %h RD=%b", din, rd);
        end
    end
endtask

// Valid K-character test
task check_k;
    input [7:0] din;
    input rd;
    input [9:0] expected_code;

    integer ones;
    integer j;
    reg expected_rd;

    begin
        data_in = din;
        rd_in = rd;
        is_k = 1'b1;
        ones = 0;

        #10;

        for (j = 0; j < 10; j = j + 1)
            if (expected_code[j])
                ones = ones + 1;

        expected_rd = rd;

        if (ones > 5)
            expected_rd = 1'b1;
        else if (ones < 5)
            expected_rd = 1'b0;

        if ((code_out === expected_code) &&
            (rd_out === expected_rd) &&
            (invalid_k === 1'b0))
            pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("K FAIL: %h RD=%b OUT=%b",
                     din, rd, code_out);
        end
    end
endtask

// Invalid K-character test
task check_invalid;
    input [7:0] din;
    input rd;

    begin
        data_in = din;
        rd_in = rd;
        is_k = 1'b1;
        #10;

        if ((code_out === 10'b0000000000) &&
            (rd_out === rd) &&
            (invalid_k === 1'b1))
            pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("INVALID K FAIL: %h RD=%b", din, rd);
        end
    end
endtask

integer i;

initial begin
    pass_count = 0;
    fail_count = 0;

    // Test all 256 normal data bytes with both RD values
    for (i = 0; i < 256; i = i + 1) begin
        check_data(i, 1'b0);
        check_data(i, 1'b1);
    end

    // K28.0 to K28.7
    check_k(8'h1C,0,10'b0011110100);
    check_k(8'h1C,1,10'b1100001011);
    check_k(8'h3C,0,10'b0011111001);
    check_k(8'h3C,1,10'b1100000110);
    check_k(8'h5C,0,10'b0011110101);
    check_k(8'h5C,1,10'b1100001010);
    check_k(8'h7C,0,10'b0011110011);
    check_k(8'h7C,1,10'b1100001100);
    check_k(8'h9C,0,10'b0011110010);
    check_k(8'h9C,1,10'b1100001101);
    check_k(8'hBC,0,10'b0011111010);
    check_k(8'hBC,1,10'b1100000101);
    check_k(8'hDC,0,10'b0011110110);
    check_k(8'hDC,1,10'b1100001001);
    check_k(8'hFC,0,10'b0011111000);
    check_k(8'hFC,1,10'b1100000111);

    // K23.7, K27.7, K29.7, K30.7
    check_k(8'hF7,0,10'b1110101000);
    check_k(8'hF7,1,10'b0001010111);
    check_k(8'hFB,0,10'b1101101000);
    check_k(8'hFB,1,10'b0010010111);
    check_k(8'hFD,0,10'b1011101000);
    check_k(8'hFD,1,10'b0100010111);
    check_k(8'hFE,0,10'b0111101000);
    check_k(8'hFE,1,10'b1000010111);

    // Invalid K characters
    check_invalid(8'h00,0);
    check_invalid(8'hAA,1);

    $display("--------------------------------");
    $display("8b10b TOP LEVEL TEST RESULTS");
    $display("PASS = %0d", pass_count);
    $display("FAIL = %0d", fail_count);
    $display("--------------------------------");

    $finish;
end

endmodule