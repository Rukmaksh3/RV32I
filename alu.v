`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/29/2026 07:56:27 AM
// Design Name: 
// Module Name: alu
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


module alu(
  input  [31:0] A, B,
  input  [3:0]  alu_control,
  output        zero,
  output reg [31:0] result
);
  always @(*) begin
    case (alu_control)
    4'b0000 : result = A + B;
    4'b0001: result = A - B;
    4'b0100: result = A << B[4:0];
    4'b0101 : result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;  // slt
    4'b0110 : result = (A < B) ? 32'd1 : 32'd0;                    // sltu
    4'b0010 : result = A ^ B;
    4'b0101 : result = A >> B[4:0];                                // srl
    4'b0100 : result = $signed(A) >>> B[4:0];                      // sra
    4'b0010: result = A | B;
    4'b0011 : result = A & B;
      default:  result = 32'b0;
    endcase
  end
  assign zero = (result == 32'b0);
endmodule 




