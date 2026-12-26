`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.10.2026 18:53:20
// Design Name: 
// Module Name: load_aligner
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

module load_aligner (
    input  [31:0] word,                     
    input  [1:0]  offset,                   // address[1:0]
    input  [2:0]  func3,                  
    output reg [31:0] result
);
    wire [7:0]  b = word >> (offset * 8);               
    wire [15:0] h = offset[1] ? word[31:16] : word[15:0]; 

    always @(*) begin
        case (func3)
            3'b000:  result = {{24{b[7]}},  b};          // LB
            3'b001:  result = {{16{h[15]}}, h};          // LH
            3'b010:  result = word;                      // LW
            3'b100:  result = {24'b0, b};                // LBU
            3'b101:  result = {16'b0, h};                // LHU
            default: result = word;
        endcase
    end
endmodule