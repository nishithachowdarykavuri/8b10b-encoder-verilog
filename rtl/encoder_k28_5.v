`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/05/2026 05:17:27 PM
// Design Name: 
// Module Name: encoder_k28_5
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


module encoder_kchar (
    input  wire [7:0] data_in,
    input  wire       rd_in,
    output reg  [9:0] code_out,
    output reg        rd_out,
    output reg        valid_k
);

    integer ones_count;
    integer i;

    always @(*) begin

        code_out = 10'b0000000000;
        rd_out = rd_in;
        valid_k = 1'b1;

        case (data_in)

            8'h1C: code_out = rd_in ? 10'b1100001011 : 10'b0011110100;
            8'h3C: code_out = rd_in ? 10'b1100000110 : 10'b0011111001;
            8'h5C: code_out = rd_in ? 10'b1100001010 : 10'b0011110101;
            8'h7C: code_out = rd_in ? 10'b1100001100 : 10'b0011110011;
            8'h9C: code_out = rd_in ? 10'b1100001101 : 10'b0011110010;
            8'hBC: code_out = rd_in ? 10'b1100000101 : 10'b0011111010;
            8'hDC: code_out = rd_in ? 10'b1100001001 : 10'b0011110110;
            8'hFC: code_out = rd_in ? 10'b1100000111 : 10'b0011111000;

            8'hF7: code_out = rd_in ? 10'b0001010111 : 10'b1110101000;
            8'hFB: code_out = rd_in ? 10'b0010010111 : 10'b1101101000;
            8'hFD: code_out = rd_in ? 10'b0100010111 : 10'b1011101000;
            8'hFE: code_out = rd_in ? 10'b1000010111 : 10'b0111101000;

            default: begin
                code_out = 10'b0000000000;
                valid_k = 1'b0;
            end

        endcase

        ones_count = 0;

        for (i = 0; i < 10; i = i + 1) begin
            if (code_out[i] == 1'b1)
                ones_count = ones_count + 1;
        end

        if (valid_k) begin
            if (ones_count > 5)
                rd_out = 1'b1;
            else if (ones_count < 5)
                rd_out = 1'b0;
            else
                rd_out = rd_in;
        end
        else begin
            rd_out = rd_in;
        end

    end

endmodule