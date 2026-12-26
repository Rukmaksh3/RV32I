`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/29/2026 08:02:34 AM
// Design Name: 
// Module Name: register_file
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


module register_file(
  input clk, reset,
  input [4:0] register_read_1, register_read_2, write_register,
  input [31:0] write_data,
  input reg_write,
  output [31:0] read_data_1, read_data_2
);
  reg [31:0] Registers [0:31];
  integer i;
  initial for (i = 0; i < 32; i = i + 1) Registers[i] = 32'b0;

  wire we = reg_write && (write_register != 5'd0);

  assign read_data_1 = reset ? 32'b0 :
                       (we && write_register == register_read_1) ? write_data :
                       Registers[register_read_1];
  assign read_data_2 = reset ? 32'b0 :
                       (we && write_register == register_read_2) ? write_data :
                       Registers[register_read_2];

  always @(posedge clk)
    if (we) Registers[write_register] <= write_data;
endmodule
