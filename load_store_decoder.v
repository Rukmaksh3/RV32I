`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/27/2026 07:28:19 PM
// Design Name: 
// Module Name: load_store_decoder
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

module load_store_decoder (
    input  [31:0] alu_result_address,       // byte address
    input  [2:0]  func3,                    
    input  [31:0] reg_read,                 // rs2 value to store
    output reg [3:0]  byte_enable,
    output reg [31:0] data
);
    wire [1:0] off = alu_result_address[1:0];

    always @(*) begin
        case (func3[1:0])
            2'b00: begin                                    // SB
                byte_enable = 4'b0001 << off;
                data        = {4{reg_read[7:0]}};
            end
            2'b01: begin                                    // SH (off[1] picks the half)
                byte_enable = off[1] ? 4'b1100 : 4'b0011;
                data        = {2{reg_read[15:0]}};
            end
            2'b10: begin                                    // SW
                byte_enable = 4'b1111;
                data        = reg_read;
            end
            default: begin
                byte_enable = 4'b0000;
                data        = reg_read;
            end
        endcase
    end

endmodule