`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 10:02:01 PM
// Design Name: 
// Module Name: encoder_5b6b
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

module encoder_5b6b (
    input  wire [4:0] data_in,
    input  wire       rd_in,
    output reg  [5:0] code_out,
    output reg        rd_out
);

    integer ones_count;
    integer i;

    always @(*) begin

        // Default values
        code_out   = 6'b000000;
        rd_out     = rd_in;
        ones_count = 0;

        // 5b/6b Encoding Table
        // rd_in = 0 : Running Disparity Negative
        // rd_in = 1 : Running Disparity Positive

        case (data_in)

            5'd0:  code_out = rd_in ? 6'b011000 : 6'b100111;
            5'd1:  code_out = rd_in ? 6'b100010 : 6'b011101;
            5'd2:  code_out = rd_in ? 6'b010010 : 6'b101101;
            5'd3:  code_out = 6'b110001;
            5'd4:  code_out = rd_in ? 6'b001010 : 6'b110101;
            5'd5:  code_out = 6'b101001;
            5'd6:  code_out = 6'b011001;
            5'd7:  code_out = rd_in ? 6'b000111 : 6'b111000;

            5'd8:  code_out = rd_in ? 6'b000110 : 6'b111001;
            5'd9:  code_out = 6'b100101;
            5'd10: code_out = 6'b010101;
            5'd11: code_out = 6'b110100;
            5'd12: code_out = 6'b001101;
            5'd13: code_out = 6'b101100;
            5'd14: code_out = 6'b011100;
            5'd15: code_out = rd_in ? 6'b101000 : 6'b010111;

            5'd16: code_out = rd_in ? 6'b100100 : 6'b011011;
            5'd17: code_out = 6'b100011;
            5'd18: code_out = 6'b010011;
            5'd19: code_out = 6'b110010;
            5'd20: code_out = 6'b001011;
            5'd21: code_out = 6'b101010;
            5'd22: code_out = 6'b011010;
            5'd23: code_out = rd_in ? 6'b000101 : 6'b111010;

            5'd24: code_out = rd_in ? 6'b001100 : 6'b110011;
            5'd25: code_out = 6'b100110;
            5'd26: code_out = 6'b010110;
            5'd27: code_out = rd_in ? 6'b001001 : 6'b110110;
            5'd28: code_out = 6'b001110;
            5'd29: code_out = rd_in ? 6'b010001 : 6'b101110;
            5'd30: code_out = rd_in ? 6'b100001 : 6'b011110;
            5'd31: code_out = rd_in ? 6'b010100 : 6'b101011;

            default: code_out = 6'b000000;

        endcase

        // Count number of 1s in the 6-bit output
        ones_count = 0;

        for (i = 0; i < 6; i = i + 1) begin
            if (code_out[i] == 1'b1)
                ones_count = ones_count + 1;
        end

        // Update Running Disparity
        if (ones_count > 3)
            rd_out = 1'b1;
        else if (ones_count < 3)
            rd_out = 1'b0;
        else
            rd_out = rd_in;

    end

endmodule

