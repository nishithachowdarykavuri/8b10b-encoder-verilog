`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 06:59:32 PM
// Design Name: 
// Module Name: encoder_3b4b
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

module encoder_3b4b (

    input  wire [4:0] x,
    input  wire [2:0] y,
    input  wire       rd_in,

    output reg  [3:0] code_out,
    output reg        rd_out

);

    reg a7_select;
    integer ones_count;
    integer i;

    always @(*) begin

        code_out = 4'b0000;
        rd_out = rd_in;
        a7_select = 1'b0;
        ones_count = 0;

        // A7 special-case selection
        if ((y == 3'd7) &&
            ((!rd_in && (x == 5'd17 ||
                         x == 5'd18 ||
                         x == 5'd20)) ||
             (rd_in && (x == 5'd11 ||
                        x == 5'd13 ||
                        x == 5'd14))))
            a7_select = 1'b1;

        // Standard 3b/4b encoding table
        case (y)

            3'd0: code_out = rd_in ? 4'b0100 : 4'b1011;

            3'd1: code_out = 4'b1001;

            3'd2: code_out = 4'b0101;

            3'd3: code_out = rd_in ? 4'b0011 : 4'b1100;

            3'd4: code_out = rd_in ? 4'b0010 : 4'b1101;

            3'd5: code_out = 4'b1010;

            3'd6: code_out = 4'b0110;

            3'd7: begin
                if (a7_select)
                    code_out = rd_in ? 4'b1000 : 4'b0111;
                else
                    code_out = rd_in ? 4'b0001 : 4'b1110;
            end

            default: code_out = 4'b0000;

        endcase

        // Calculate output running disparity
        for (i = 0; i < 4; i = i + 1) begin
            if (code_out[i])
                ones_count = ones_count + 1;
        end

        if (ones_count > 2)
            rd_out = 1'b1;
        else if (ones_count < 2)
            rd_out = 1'b0;
        else
            rd_out = rd_in;

    end

endmodule



