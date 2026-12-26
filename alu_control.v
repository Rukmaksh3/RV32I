`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/22/2026 02:59:06 AM
// Design Name: 
// Module Name: alu_control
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


module alu_control (
    input  [1:0] alu_op,
    input  [2:0] func3,
    input        func7_5,       
    output reg [3:0] result
);

  
    localparam [3:0] ALU_ADD  = 4'b0000,
                     ALU_SUB  = 4'b0001,
                     ALU_AND  = 4'b0010,
                     ALU_OR   = 4'b0011,
                     ALU_XOR  = 4'b0100,
                     ALU_SLT  = 4'b0101,
                     ALU_SLTU = 4'b0110,
                     ALU_SLL  = 4'b0111,
                     ALU_SRL  = 4'b1000,
                     ALU_SRA  = 4'b1001;

    always @(*) begin
        case (alu_op)
            2'b00:   result = ALU_ADD;        
            2'b01:   result = ALU_SUB;        

            2'b10: begin                      // R-type
                case (func3)
                    3'b000:  result = func7_5 ? ALU_SUB : ALU_ADD;
                    3'b001:  result = ALU_SLL;
                    3'b010:  result = ALU_SLT;
                    3'b011:  result = ALU_SLTU;
                    3'b100:  result = ALU_XOR;
                    3'b101:  result = func7_5 ? ALU_SRA : ALU_SRL;
                    3'b110:  result = ALU_OR;
                    3'b111:  result = ALU_AND;
                    default: result = ALU_ADD;
                endcase
            end

            2'b11: begin                      // I-type
                case (func3)
                    3'b000:  result = ALU_ADD;                        // ADDI (never SUB)
                    3'b001:  result = ALU_SLL;                        
                    3'b010:  result = ALU_SLT;
                    3'b011:  result = ALU_SLTU;
                    3'b100:  result = ALU_XOR;
                    3'b101:  result = func7_5 ? ALU_SRA : ALU_SRL;    
                    3'b110:  result = ALU_OR;
                    3'b111:  result = ALU_AND;
                    default: result = ALU_ADD;
                endcase
            end

            default: result = ALU_ADD;
        endcase
    end
endmodule