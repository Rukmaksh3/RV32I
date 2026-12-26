`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/29/2026 07:10:38 AM
// Design Name: 
// Module Name: instruction_mem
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



module instruction_mem #(
    parameter INIT_FILE = 0,//"\\wsl.localhost\Ubuntu\home\rikaa\asic_design\riscv\program.hex",
    parameter ADDR_WORDS = 256              
)(
    input         clk,                      
    input  [31:0] address,                  
    output [31:0] instruction
);

    localparam [31:0] NOP = 32'h0000_0013; 
    localparam        AW  = $clog2(ADDR_WORDS);

    reg [31:0] mem [0:ADDR_WORDS-1];

    integer i;
    initial begin
        for (i = 0; i < ADDR_WORDS; i = i + 1)
            mem[i] = NOP;
      //  $readmemh(INIT_FILE, mem);
    end

    wire        in_range = (address[31:AW+2] == 0);
    wire [AW-1:0] index  = address[AW+1:2];

    assign instruction = in_range ? mem[index] : NOP;

endmodule
