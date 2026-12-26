`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/03/2026 02:46:38 PM
// Design Name: 
// Module Name: control_unit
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

module control_unit (
    input  [6:0] op,

    output reg       reg_write,
    output reg       mem_read,
    output reg       mem_write,
    output reg       memtoReg,
    output reg       alu_src,     // 0: rs2, 1: immediate
    output reg [1:0] alu_op,      
    output reg [2:0] imm_src,     
    output reg       branch,
    output reg       jump,        // JAL
    output reg       jalr,        
    output reg       use_rs1,     
    output reg       use_rs2      
);

    localparam [6:0] OP_R      = 7'b0110011;
    localparam [6:0] OP_I      = 7'b0010011;
    localparam [6:0] OP_LOAD   = 7'b0000011;
    localparam [6:0] OP_STORE  = 7'b0100011;
    localparam [6:0] OP_BRANCH = 7'b1100011;
    localparam [6:0] OP_JAL    = 7'b1101111;
    localparam [6:0] OP_JALR   = 7'b1100111;
    // HALTOP (7'b1111111) 

    always @(*) begin
        reg_write = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        memtoReg  = 1'b0;
        alu_src   = 1'b0;
        alu_op    = 2'b00;
        imm_src   = 3'b000;
        branch    = 1'b0;
        jump      = 1'b0;
        jalr      = 1'b0;
        use_rs1   = 1'b0;
        use_rs2   = 1'b0;

        case (op)
            OP_R: begin
                reg_write = 1'b1;
                alu_op    = 2'b10;
                use_rs1   = 1'b1;
                use_rs2   = 1'b1;
            end

            OP_I: begin                       
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b11;
                imm_src   = 3'b000;
                use_rs1   = 1'b1;
            end

            OP_LOAD: begin                    
                reg_write = 1'b1;
                mem_read  = 1'b1;
                memtoReg  = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;            // address = rs1 + imm
                imm_src   = 3'b000;
                use_rs1   = 1'b1;
            end

            OP_STORE: begin                   
                mem_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;            // address = rs1 + imm
                imm_src   = 3'b001;
                use_rs1   = 1'b1;
                use_rs2   = 1'b1;
            end

            OP_BRANCH: begin                 
                branch    = 1'b1;
                alu_op    = 2'b01;
                imm_src   = 3'b010;
                use_rs1   = 1'b1;
                use_rs2   = 1'b1;
            end

            OP_JAL: begin
                reg_write = 1'b1;
                jump      = 1'b1;
                imm_src   = 3'b100;
            end

            OP_JALR: begin
                reg_write = 1'b1;
                jalr      = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;            // target = rs1 + imm
                imm_src   = 3'b000;
                use_rs1   = 1'b1;
            end

            default: ;                     
        endcase
    end
endmodule
