`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/29/2026 07:14:25 AM
// Design Name: 
// Module Name: data_memory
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

module data_memory #(
    parameter DEPTH_WORDS = 256             
)(
    input         clk,
    input  [31:0] address,                 
    input  [31:0] write_data,             
    input         mem_read,
    input         mem_write,
    input  [3:0]  byte_enable,              
    output [31:0] read_data                 
);

    localparam AW = $clog2(DEPTH_WORDS);

    reg [31:0] mem [0:DEPTH_WORDS-1];

    integer i;
    initial begin
        for (i = 0; i < DEPTH_WORDS; i = i + 1)
            mem[i] = 32'b0;
    end

    wire          in_range = (address[31:AW+2] == 0);
    wire [AW-1:0] index    = address[AW+1:2];

   
    always @(posedge clk) begin
        if (mem_write && in_range) begin
            if (byte_enable[0]) mem[index][7:0]   <= write_data[7:0];
            if (byte_enable[1]) mem[index][15:8]  <= write_data[15:8];
            if (byte_enable[2]) mem[index][23:16] <= write_data[23:16];
            if (byte_enable[3]) mem[index][31:24] <= write_data[31:24];
        end
    end

    assign read_data = (mem_read && in_range) ? mem[index] : 32'b0;

endmodule