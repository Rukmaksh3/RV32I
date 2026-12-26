`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2026 10:14:49 PM
// Design Name: 
// Module Name: datapath2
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
module datapath2 #(
   parameter INIT_FILE = "C:/Users/rikaa/Desktop/program.hex"
)(
    input  clk,
    input  reset,          // active-low
    output halted          // goes high once HALT has reached WB
);

    localparam [31:0] NOP    = 32'h0000_0013;   // addi x0,x0,0
    localparam [6:0]  HALTOP = 7'b1111111;

   
    wire        stall;              // load-use hazard
    wire        redirect;           // branch taken / jump (resolved in EX)
    wire [31:0] redirect_target;
    wire        halt_id;            // HALT currently in ID (and not flushed)


    // IF STAGE
    reg  [31:0] pc;
    wire [31:0] pc_plus4 = pc + 32'd4;
    wire [31:0] instruction;

  
 instruction_mem #(
    .INIT_FILE (INIT_FILE),
    .ADDR_WORDS(256)
) im (
    .clk        (clk),
    .address    (pc),
    .instruction(instruction)
);

    wire        pc_write = redirect | (~stall & ~halt_id);
    wire [31:0] next_pc  = redirect ? redirect_target : pc_plus4;

    always @(posedge clk) begin
        if (!reset)         pc <= 32'b0;
        else if (pc_write)  pc <= next_pc;
    end

    //-- IF/ID 
    reg [31:0] if_id_pc;
    reg [31:0] if_id_instr;

    always @(posedge clk) begin
        if (!reset || redirect) begin          // flush wrong-path instruction
            if_id_pc    <= 32'b0;
            if_id_instr <= NOP;
        end else if (~stall & ~halt_id) begin  // otherwise hold on stall/halt
            if_id_pc    <= pc;
            if_id_instr <= instruction;
        end
    end


    // ID STAGE
    wire [6:0] id_op      = if_id_instr[6:0];
    wire [4:0] id_rd      = if_id_instr[11:7];
    wire [2:0] id_funct3  = if_id_instr[14:12];
    wire [4:0] id_rs1     = if_id_instr[19:15];
    wire [4:0] id_rs2     = if_id_instr[24:20];
    wire       id_funct7_5= if_id_instr[30];

 wire       c_reg_write, c_mem_read, c_mem_write, c_mem_to_reg, c_alu_src;
wire       c_branch, c_jump, c_jalr, c_use_rs1, c_use_rs2;
wire [1:0] c_alu_op;
wire [2:0] imm_src;

control_unit cu (
    .op        (id_op),
    .reg_write (c_reg_write),
    .mem_read  (c_mem_read),
    .mem_write (c_mem_write),
    .memtoReg  (c_mem_to_reg),
    .alu_src   (c_alu_src),
    .alu_op    (c_alu_op),
    .imm_src   (imm_src),
    .branch    (c_branch),
    .jump      (c_jump),
    .jalr      (c_jalr),
    .use_rs1   (c_use_rs1),
    .use_rs2   (c_use_rs2)
);

    assign halt_id = (id_op == HALTOP) & ~redirect;

    // immediate
    wire [31:0] id_imm;
   sign_extension se(
   .instr(if_id_instr),
   .immsrc(imm_src),
   .immext(id_imm)
   );

    // register file (write port driven from WB stage)
    wire [31:0] id_rs1_val, id_rs2_val;
    wire        wb_reg_write;
    wire [4:0]  wb_rd;
    wire [31:0] wb_data;

    register_file rf (
        .clk       (clk),
        .reset     (reset),
        .register_read_1 (id_rs1),
        .register_read_2 (id_rs2),
        .write_register (wb_rd),
        .write_data(wb_data),
        .reg_write (wb_reg_write),
        .read_data_1(id_rs1_val),
        .read_data_2(id_rs2_val)
    );

    // ID/EX registers
    reg [31:0] id_ex_pc, id_ex_rs1_val, id_ex_rs2_val, id_ex_imm;
    reg [4:0]  id_ex_rs1, id_ex_rs2, id_ex_rd;
    reg [2:0]  id_ex_funct3;
    reg      id_ex_funct7_5;
    reg [1:0]  id_ex_alu_op;
    reg        id_ex_alu_src, id_ex_mem_read, id_ex_mem_write;
    reg        id_ex_reg_write, id_ex_mem_to_reg;
    reg        id_ex_branch, id_ex_jump, id_ex_jalr, id_ex_halt;

    // load-use hazard detection
    assign stall = id_ex_mem_read && (id_ex_rd != 5'd0) &&
                   ((c_use_rs1 && (id_ex_rd == id_rs1)) ||
                    (c_use_rs2 && (id_ex_rd == id_rs2)));

    wire id_bubble = stall | redirect | halt_id | ~reset;

    always @(posedge clk) begin
        // data path (always loaded)
        id_ex_pc       <= if_id_pc;
        id_ex_rs1_val  <= id_rs1_val;
        id_ex_rs2_val  <= id_rs2_val;
        id_ex_imm      <= id_imm;
        id_ex_rs1      <= id_rs1;
        id_ex_rs2      <= id_rs2;
        id_ex_rd       <= id_rd;
        id_ex_funct3   <= id_funct3;
        id_ex_funct7_5 <= id_funct7_5;

        // control path (zeroed to make a bubble)
        if (id_bubble) begin
            id_ex_alu_op     <= 2'b00;
            id_ex_alu_src    <= 1'b0;
            id_ex_mem_read   <= 1'b0;
            id_ex_mem_write  <= 1'b0;
            id_ex_reg_write  <= 1'b0;
            id_ex_mem_to_reg <= 1'b0;
            id_ex_branch     <= 1'b0;
            id_ex_jump       <= 1'b0;
            id_ex_jalr       <= 1'b0;
        end else begin
           // id_ex_alu_op     <= c_alu_op;
            id_ex_alu_src    <= c_alu_src;
            id_ex_mem_read   <= c_mem_read;
            id_ex_mem_write  <= c_mem_write;
            id_ex_reg_write  <= c_reg_write;
            id_ex_mem_to_reg <= c_mem_to_reg;
            id_ex_branch     <= c_branch;
            id_ex_jump       <= c_jump;
            id_ex_jalr       <= c_jalr;
        end
        id_ex_halt <= reset & halt_id;
    end

    // EX STAGE
  
    // EX/MEM registers (declared here because forwarding reads them)
    reg [31:0] ex_mem_result, ex_mem_store_data;
    reg [4:0]  ex_mem_rd;
    reg        ex_mem_mem_read, ex_mem_mem_write;
    reg        ex_mem_reg_write, ex_mem_mem_to_reg, ex_mem_halt;

    // MEM/WB registers
    reg [31:0] mem_wb_result, mem_wb_mem_data;
    reg [4:0]  mem_wb_rd;
    reg        mem_wb_reg_write, mem_wb_mem_to_reg, mem_wb_halt;

    // forwarding
    reg [1:0] fwd_a_sel, fwd_b_sel;
    always @(*) begin
        fwd_a_sel = 2'b00;
        if (ex_mem_reg_write && ex_mem_rd != 5'd0 && ex_mem_rd == id_ex_rs1)
            fwd_a_sel = 2'b01;
        else if (mem_wb_reg_write && mem_wb_rd != 5'd0 && mem_wb_rd == id_ex_rs1)
            fwd_a_sel = 2'b10;

        fwd_b_sel = 2'b00;
        if (ex_mem_reg_write && ex_mem_rd != 5'd0 && ex_mem_rd == id_ex_rs2)
            fwd_b_sel = 2'b01;
        else if (mem_wb_reg_write && mem_wb_rd != 5'd0 && mem_wb_rd == id_ex_rs2)
            fwd_b_sel = 2'b10;
    end

    wire [31:0] fwd_a = (fwd_a_sel == 2'b01) ? ex_mem_result :
                        (fwd_a_sel == 2'b10) ? wb_data       : id_ex_rs1_val;
    wire [31:0] fwd_b = (fwd_b_sel == 2'b01) ? ex_mem_result :
                        (fwd_b_sel == 2'b10) ? wb_data       : id_ex_rs2_val;

    wire [31:0] alu_in_a = fwd_a;
    wire [31:0] alu_in_b = id_ex_alu_src ? id_ex_imm : fwd_b;

    wire [3:0]  alu_ctrl;
    wire [31:0] alu_result;
    wire        alu_zero;

  alu_control aluc (
    .alu_op  (id_ex_alu_op),
    .func3   (id_ex_funct3),
    .func7_5 (id_ex_funct7_5),
    .result  (alu_ctrl)
);

    alu ALU (
        .A        (alu_in_a),
        .B        (alu_in_b),
        .alu_control (alu_ctrl),
        .result   (alu_result),
        .zero     (alu_zero)
    );

    // branch / jump(comparison uses forwarded operands)
    wire        eq           = (fwd_a == fwd_b);
    wire        branch_taken = id_ex_branch & (id_ex_funct3[0] ? ~eq : eq);
    wire [31:0] pc_branch    = id_ex_pc + id_ex_imm;           // BEQ/BNE/JAL
    wire [31:0] pc_jalr      = alu_result & 32'hFFFF_FFFE;     // rs1 + imm, bit0 cleared

    assign redirect        = branch_taken | id_ex_jump | id_ex_jalr;
    assign redirect_target = id_ex_jalr ? pc_jalr : pc_branch;

    // value passed down the pipe: link address for JAL/JALR, else ALU result
    wire [31:0] ex_result = (id_ex_jump | id_ex_jalr) ? (id_ex_pc + 32'd4)
                                                      : alu_result;

    // EX/MEM 
    
      reg [2:0] ex_mem_funct3;
       always_comb begin   
      if(!reset)begin 
      ex_mem_funct3 <= 3'b0;
       end
       else  begin 
          ex_mem_funct3 <= id_ex_funct3;
          end
          end
// reset block:   ex_mem_funct3 <= 3'b0;
// normal block:  ex_mem_funct3 <= id_ex_funct3;


  
    always @(posedge clk) begin
        if (!reset) begin
            ex_mem_result      <= 32'b0;
            ex_mem_store_data  <= 32'b0;
            ex_mem_rd          <= 5'b0;
            ex_mem_mem_read    <= 1'b0;
            ex_mem_mem_write   <= 1'b0;
            ex_mem_reg_write   <= 1'b0;
            ex_mem_mem_to_reg  <= 1'b0;
            ex_mem_halt        <= 1'b0;
        end else begin
            ex_mem_result      <= ex_result;
            ex_mem_store_data  <= fwd_b;          // forwarded rs2 for SW
            ex_mem_rd          <= id_ex_rd;
            ex_mem_mem_read    <= id_ex_mem_read;
            ex_mem_mem_write   <= id_ex_mem_write;
            ex_mem_reg_write   <= id_ex_reg_write;
            ex_mem_mem_to_reg  <= id_ex_mem_to_reg;
            ex_mem_halt        <= id_ex_halt;
        end
    end
    // MEM STAGE
    
                wire [31:0] mem_read_data;
            
               wire [3:0]  mem_be;
            wire [31:0] mem_store_data;
            wire [31:0] mem_raw_data;
     

            load_store_decoder lsd (
                .alu_result_address(ex_mem_result),
                .func3             (ex_mem_funct3),
                .reg_read          (ex_mem_store_data),
                .byte_enable       (mem_be),
                .data              (mem_store_data)
            );
            
            data_memory dmem (
                .clk        (clk),
                .address    (ex_mem_result),
                .write_data (mem_store_data),
                .mem_read   (ex_mem_mem_read),
                .mem_write  (ex_mem_mem_write),
                .byte_enable(mem_be),
                .read_data  (mem_raw_data)
            );
            
            load_aligner la (
                .word  (mem_raw_data),
                .offset(ex_mem_result[1:0]),
                .func3 (ex_mem_funct3),
                .result(mem_read_data)
            );
            
    // MEM/WB 
    always @(posedge clk) begin
        if (!reset) begin
            mem_wb_result     <= 32'b0;
            mem_wb_mem_data   <= 32'b0;
            mem_wb_rd         <= 5'b0;
            mem_wb_reg_write  <= 1'b0;
            mem_wb_mem_to_reg <= 1'b0;
            mem_wb_halt       <= 1'b0;
        end else begin
            mem_wb_result     <= ex_mem_result;
            mem_wb_mem_data   <= mem_read_data;
            mem_wb_rd         <= ex_mem_rd;
            mem_wb_reg_write  <= ex_mem_reg_write;
            mem_wb_mem_to_reg <= ex_mem_mem_to_reg;
            mem_wb_halt       <= ex_mem_halt;
        end
    end


    // WB STAGE

    assign wb_data      = mem_wb_mem_to_reg ? mem_wb_mem_data : mem_wb_result;
    assign wb_rd        = mem_wb_rd;
    assign wb_reg_write = mem_wb_reg_write;

    reg halted_r;
    always @(posedge clk) begin
        if (!reset)           halted_r <= 1'b0;
        else if (mem_wb_halt) halted_r <= 1'b1;
    end
    assign halted = halted_r;

endmodule


