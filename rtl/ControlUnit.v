`timescale 1ns / 1ps
`include "ctrl_signal_def.v"
`include "instruction_def.v"

// Combinational instruction decoder plus fetch control and load-use interlock.
module ControlUnit(
    input clk, input rst,
    input [6:0] opcode, input [6:0] funct7, input [2:0] funct3,
    input [4:0] rs1, input [4:0] rs2, input [4:0] rd,
    input ifid_valid,
    input idex_valid, input idex_memread, input [4:0] idex_rd,
    input mispredict,
    output reg PCWrite, output reg IMEnable, output reg IFIDWrite,
    output reg RegWrite, output reg MemWrite, output reg MemRead,
    output reg ImmZeroExtend, output reg UseImmediate,
    output reg [1:0] ResultSrc, output reg [3:0] ALUControl,
    output reg DecodeValid, output reg FlushFetch, output reg HazardStall
);
    reg uses_rs1, uses_rs2;
    reg flush_pending;
    reg halted;

    always @(*) begin
        RegWrite = 1'b0;
        MemWrite = 1'b0;
        MemRead = 1'b0;
        ImmZeroExtend = 1'b0;
        UseImmediate = 1'b0;
        ResultSrc = `RESULT_ALU;
        ALUControl = `ALU_ADD;
        uses_rs1 = 1'b0;
        uses_rs2 = 1'b0;

        case (opcode)
            `INSTR_RTYPE_OP: begin
                RegWrite = (rd != 5'b0);
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;
                case ({funct7, funct3})
                    `INSTR_ADD_FUNCT: ALUControl = `ALU_ADD;
                    `INSTR_SUB_FUNCT: ALUControl = `ALU_SUB;
                    `INSTR_AND_FUNCT: ALUControl = `ALU_AND;
                    `INSTR_OR_FUNCT : ALUControl = `ALU_OR;
                    `INSTR_XOR_FUNCT: ALUControl = `ALU_XOR;
                    `INSTR_SLL_FUNCT: ALUControl = `ALU_SLL;
                    `INSTR_SRL_FUNCT: ALUControl = `ALU_SRL;
                    `INSTR_SRA_FUNCT: ALUControl = `ALU_SRA;
                    default: RegWrite = 1'b0;
                endcase
            end
            `INSTR_ITYPE_OP: begin
                RegWrite = (rd != 5'b0);
                uses_rs1 = 1'b1;
                UseImmediate = 1'b1;
                case (funct3)
                    `INSTR_ADDI_FUNCT: ALUControl = `ALU_ADD;
                    `INSTR_ORI_FUNCT: begin
                        ALUControl = `ALU_OR;
                        ImmZeroExtend = 1'b1;
                    end
                    default: RegWrite = 1'b0;
                endcase
            end
            `INSTR_LW_OP: begin
                RegWrite = (rd != 5'b0);
                MemRead = 1'b1;
                uses_rs1 = 1'b1;
                UseImmediate = 1'b1;
                ResultSrc = `RESULT_MEM;
            end
            `INSTR_SW_OP: begin
                MemWrite = 1'b1;
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;
                UseImmediate = 1'b1;
            end
            `INSTR_BTYPE_OP: begin
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;
                ALUControl = `ALU_SUB;
            end
            `INSTR_JAL_OP: begin
                RegWrite = (rd != 5'b0);
                ResultSrc = `RESULT_PC4;
            end
            `INSTR_JALR_OP: begin
                RegWrite = (rd != 5'b0);
                uses_rs1 = 1'b1;
                UseImmediate = 1'b1;
                ResultSrc = `RESULT_PC4;
            end
            default: begin end
        endcase

        HazardStall = ifid_valid && idex_valid && idex_memread &&
                      (idex_rd != 5'b0) &&
                      ((uses_rs1 && (rs1 == idex_rd)) ||
                       (uses_rs2 && (rs2 == idex_rd)));
        FlushFetch = mispredict || flush_pending;
        DecodeValid = ifid_valid && (opcode != 7'b0) &&
                      !HazardStall && !FlushFetch && !halted;

        PCWrite = mispredict || (!halted && !HazardStall);
        IMEnable = !halted && !HazardStall;
        IFIDWrite = !halted && !HazardStall && !FlushFetch;

        if (rst) begin
            PCWrite = 1'b0;
            IMEnable = 1'b0;
            IFIDWrite = 1'b0;
            DecodeValid = 1'b0;
            FlushFetch = 1'b0;
            HazardStall = 1'b0;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            flush_pending <= 1'b0;
            halted <= 1'b0;
        end else begin
            flush_pending <= mispredict;
            if (!FlushFetch && !HazardStall && ifid_valid && (opcode == 7'b0))
                halted <= 1'b1;
        end
    end
endmodule
