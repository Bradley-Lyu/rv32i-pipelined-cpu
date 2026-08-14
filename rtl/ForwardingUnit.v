`timescale 1ns / 1ps

// Selects the newest available producer for each EX-stage source operand.
// 00: ID/EX value, 01: MEM/WB result, 10: EX/MEM result.
module ForwardingUnit(
    input [4:0] idex_rs1, input [4:0] idex_rs2,
    input exmem_regwrite, input exmem_memread, input [4:0] exmem_rd,
    input memwb_regwrite, input [4:0] memwb_rd,
    output reg [1:0] ForwardA, output reg [1:0] ForwardB
);
    always @(*) begin
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        if (memwb_regwrite && (memwb_rd != 5'b0) && (memwb_rd == idex_rs1))
            ForwardA = 2'b01;
        if (memwb_regwrite && (memwb_rd != 5'b0) && (memwb_rd == idex_rs2))
            ForwardB = 2'b01;

        // EX/MEM has priority because it contains the newer instruction.
        // A load is excluded because its data is not available until MEM/WB.
        if (exmem_regwrite && !exmem_memread &&
            (exmem_rd != 5'b0) && (exmem_rd == idex_rs1))
            ForwardA = 2'b10;
        if (exmem_regwrite && !exmem_memread &&
            (exmem_rd != 5'b0) && (exmem_rd == idex_rs2))
            ForwardB = 2'b10;
    end
endmodule
