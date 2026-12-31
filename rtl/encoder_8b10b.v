`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 09:44:00 PM
// Design Name: 
// Module Name: encoder_8b10b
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

module encoder_8b10b (
    input  wire [7:0] data_in,
    input  wire       rd_in,
    input  wire       is_k,
    output wire [9:0] code_out,
    output wire       rd_out,
    output wire       invalid_k
);

    wire [4:0] x;
    wire [2:0] y;

    wire [5:0] code_6b;
    wire [3:0] code_4b;
    wire [9:0] data_code;

    wire rd_mid;
    wire data_rd;

    wire [9:0] k_code;
    wire k_rd;
    wire valid_k;

    assign x = data_in[4:0];
    assign y = data_in[7:5];

    encoder_5b6b stage1 (
        .data_in(x),
        .rd_in(rd_in),
        .code_out(code_6b),
        .rd_out(rd_mid)
    );

    encoder_3b4b stage2 (
        .x(x),
        .y(y),
        .rd_in(rd_mid),
        .code_out(code_4b),
        .rd_out(data_rd)
    );

    assign data_code = {code_6b, code_4b};

    encoder_kchar stage3 (
        .data_in(data_in),
        .rd_in(rd_in),
        .code_out(k_code),
        .rd_out(k_rd),
        .valid_k(valid_k)
    );

    assign invalid_k = is_k && !valid_k;

    assign code_out =
        invalid_k ? 10'b0000000000 :
        is_k      ? k_code :
                    data_code;

    assign rd_out =
        invalid_k ? rd_in :
        is_k      ? k_rd :
                    data_rd;

endmodule
