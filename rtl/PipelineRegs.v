`timescale 1ns / 1ps
module IDEX(
    input clk, input rst, input valid_in,
    input [31:0] pc_in, input [31:0] a_in, input [31:0] b_in,
    input [31:0] imm_in, input [4:0] rs1_in, input [4:0] rs2_in,
    input [4:0] rd_in, input [2:0] funct3_in, input [6:0] opcode_in,
    input [3:0] aluop_in, input use_imm_in, input [1:0] result_src_in,
    input regwrite_in, input memwrite_in, input memread_in,
    input pred_taken_in, input [31:0] pred_target_in,
    output reg valid, output reg [31:0] pc, output reg [31:0] a,
    output reg [31:0] b, output reg [31:0] imm,
    output reg [4:0] rs1, output reg [4:0] rs2, output reg [4:0] rd,
    output reg [2:0] funct3, output reg [6:0] opcode,
    output reg [3:0] aluop, output reg use_imm, output reg [1:0] result_src,
    output reg regwrite, output reg memwrite, output reg memread,
    output reg pred_taken, output reg [31:0] pred_target
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin valid<=0; pc<=0; a<=0; b<=0; imm<=0; rs1<=0; rs2<=0; rd<=0;
            funct3<=0; opcode<=0; aluop<=0; use_imm<=0; result_src<=0;
            regwrite<=0; memwrite<=0; memread<=0; pred_taken<=0; pred_target<=0;
        end else begin
            valid<=valid_in; pc<=pc_in; a<=a_in; b<=b_in; imm<=imm_in;
            rs1<=rs1_in; rs2<=rs2_in; rd<=rd_in; funct3<=funct3_in; opcode<=opcode_in;
            aluop<=aluop_in; use_imm<=use_imm_in; result_src<=result_src_in;
            regwrite<=regwrite_in; memwrite<=memwrite_in; memread<=memread_in;
            pred_taken<=pred_taken_in; pred_target<=pred_target_in;
        end
    end
endmodule

module EXMEM(
    input clk, input rst, input valid_in, input [31:0] alu_in,
    input [31:0] store_in, input [31:0] pc4_in, input [4:0] rd_in,
    input [6:0] opcode_in, input [1:0] result_src_in,
    input regwrite_in, input memwrite_in, input memread_in,
    output reg valid, output reg [31:0] alu, output reg [31:0] store_data,
    output reg [31:0] pc4, output reg [4:0] rd, output reg [6:0] opcode,
    output reg [1:0] result_src, output reg regwrite, output reg memwrite,
    output reg memread
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin valid<=0; alu<=0; store_data<=0; pc4<=0; rd<=0; opcode<=0;
            result_src<=0; regwrite<=0; memwrite<=0; memread<=0;
        end else begin valid<=valid_in; alu<=alu_in; store_data<=store_in; pc4<=pc4_in;
            rd<=rd_in; opcode<=opcode_in; result_src<=result_src_in; regwrite<=regwrite_in;
            memwrite<=memwrite_in; memread<=memread_in;
        end
    end
endmodule

module MEMWB(
    input clk, input rst, input valid_in, input [31:0] alu_in,
    input [31:0] pc4_in, input [4:0] rd_in, input [6:0] opcode_in,
    input [1:0] result_src_in, input regwrite_in,
    output reg valid, output reg [31:0] alu, output reg [31:0] pc4,
    output reg [4:0] rd, output reg [6:0] opcode,
    output reg [1:0] result_src, output reg regwrite
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin valid<=0; alu<=0; pc4<=0; rd<=0; opcode<=0; result_src<=0; regwrite<=0; end
        else begin valid<=valid_in; alu<=alu_in; pc4<=pc4_in; rd<=rd_in;
            opcode<=opcode_in; result_src<=result_src_in; regwrite<=regwrite_in; end
    end
endmodule
