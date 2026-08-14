`timescale 1ns / 1ps
`include "ctrl_signal_def.v"

module ALU(input signed [31:0] A, input signed [31:0] B,
           input [3:0] ALUOp, output reg signed [31:0] ALU_result);

    always @(*) begin
        case (ALUOp)
            `ALU_ADD: ALU_result = A + B;
            `ALU_SUB: ALU_result = A - B;
            `ALU_AND: ALU_result = A & B;
            `ALU_OR : ALU_result = A | B;
            `ALU_XOR: ALU_result = A ^ B;
            `ALU_SRA: ALU_result = A >>> B[4:0];
            `ALU_SLL: ALU_result = A << B[4:0];
            `ALU_SRL: ALU_result = A >> B[4:0];
            default : ALU_result = 32'b0;
        endcase
    end
endmodule
