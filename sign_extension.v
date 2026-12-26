`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/02/2026 01:20:30 AM
// Design Name: 
// Module Name: sign_extension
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


module sign_extension (
    input  [31:0] instr,
    input  [2:0]  immsrc,
    output reg [31:0] immext
);

    always @(*) begin
        case (immsrc)
            // I-type
            3'b000: immext = {{20{instr[31]}}, instr[31:20]};

            // S-type  
            3'b001: immext = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B-type
            3'b010: immext = {{19{instr[31]}}, instr[31], instr[7],
                              instr[30:25], instr[11:8], 1'b0};

            // U-type
            3'b011: immext = {instr[31:12], 12'b0};

            // J-type
            3'b100: immext = {{11{instr[31]}}, instr[31], instr[19:12],
                              instr[20], instr[30:21], 1'b0};

            default: immext = 32'b0;     
        endcase
    end
endmodule