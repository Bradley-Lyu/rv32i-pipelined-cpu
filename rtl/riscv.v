`timescale 1ns / 1ps
`include "ctrl_signal_def.v"
`include "instruction_def.v"

module riscv(clk, rst);
    input clk, rst;

    wire PCWrite, IFIDWrite, IMEnable, FlushFetch, HazardStall, DecodeValid;
    wire dec_regwrite, dec_memwrite, dec_memread, dec_imm_zero, dec_use_imm;
    wire [1:0] dec_result_src;
    wire [3:0] dec_alu_control;
    wire [31:0] PC, NPC, in_ins, out_ins;
    wire [11:2] in_ins_addr, out_ins_addr;
    wire ifid_valid;
    wire fetch_pred_taken, im_pred_taken, ifid_pred_taken;
    wire [31:0] fetch_pred_target, im_pred_target, ifid_pred_target;
    wire [6:0] opcode = out_ins[6:0];
    wire [6:0] funct7 = out_ins[31:25];
    wire [2:0] funct3 = out_ins[14:12];
    wire [4:0] rs1 = out_ins[19:15];
    wire [4:0] rs2 = out_ins[24:20];
    wire [4:0] rd = out_ins[11:7];
    wire [31:0] decode_pc = 32'h00002000 + {20'b0, out_ins_addr, 2'b00};
    wire [31:0] imm_i = dec_imm_zero ? {20'b0,out_ins[31:20]} :
                                            {{20{out_ins[31]}},out_ins[31:20]};
    wire [31:0] imm_s = {{20{out_ins[31]}},out_ins[31:25],out_ins[11:7]};
    wire [31:0] imm_b = {{19{out_ins[31]}},out_ins[31],out_ins[7],out_ins[30:25],out_ins[11:8],1'b0};
    wire [31:0] imm_j = {{11{out_ins[31]}},out_ins[31],out_ins[19:12],out_ins[20],out_ins[30:21],1'b0};
    wire [31:0] decode_imm = (opcode == `INSTR_SW_OP) ? imm_s :
                             (opcode == `INSTR_BTYPE_OP) ? imm_b :
                             (opcode == `INSTR_JAL_OP) ? imm_j : imm_i;

    // ID stage and decoded control
    wire [31:0] rf_rs1_data, rf_rs2_data;
    wire idex_valid, idex_regwrite, idex_memwrite, idex_memread;
    wire [31:0] idex_pc, idex_a, idex_b, idex_imm;
    wire [4:0] idex_rs1, idex_rs2, idex_rd;
    wire [2:0] idex_funct3;
    wire [6:0] idex_opcode;
    wire [3:0] idex_aluop;
    wire idex_use_imm;
    wire [1:0] idex_result_src;
    wire idex_pred_taken;
    wire [31:0] idex_pred_target;

    // EX/MEM payload
    wire exmem_valid, exmem_regwrite, exmem_memwrite, exmem_memread;
    wire [31:0] exmem_alu, exmem_store, exmem_pc4;
    wire [4:0] exmem_rd;
    wire [6:0] exmem_opcode;
    wire [1:0] exmem_result_src;

    // MEM/WB payload and architectural write-back
    wire memwb_valid, memwb_regwrite;
    wire [31:0] memwb_alu, memwb_pc4;
    wire [4:0] memwb_rd;
    wire [6:0] memwb_opcode;
    wire [1:0] memwb_result_src;
    wire [31:0] mem_read_data;
    wire [31:0] writeback_data = (memwb_result_src == `RESULT_MEM) ? mem_read_data :
                     (memwb_result_src == `RESULT_PC4) ? memwb_pc4 : memwb_alu;
    wire [4:0] writeback_rd = memwb_rd;
    wire rf_write_enable = memwb_valid && memwb_regwrite;
    wire dm_write_enable = exmem_valid && exmem_memwrite;

    // EX-stage forwarding. The unit produces textbook 2-bit mux controls.
    wire [31:0] exmem_forward = (exmem_result_src == `RESULT_PC4) ? exmem_pc4 : exmem_alu;
    wire [1:0] forward_a_select, forward_b_select;
    wire [31:0] forwarded_a = (forward_a_select == 2'b10) ? exmem_forward :
                              (forward_a_select == 2'b01) ? writeback_data : idex_a;
    wire [31:0] forwarded_b = (forward_b_select == 2'b10) ? exmem_forward :
                              (forward_b_select == 2'b01) ? writeback_data : idex_b;
    wire [31:0] alu_b = idex_use_imm ? idex_imm : forwarded_b;
    wire [31:0] alu_result;

    // EX-stage control-flow verification
    wire branch_equal = (forwarded_a == forwarded_b);
    wire branch_taken = idex_valid && (idex_opcode == `INSTR_BTYPE_OP) &&
                        (((idex_funct3 == `INSTR_BEQ_FUNCT) && branch_equal) ||
                         ((idex_funct3 == `INSTR_BNE_FUNCT) && !branch_equal));
    wire jump_taken = idex_valid && ((idex_opcode == `INSTR_JAL_OP) ||
                                      (idex_opcode == `INSTR_JALR_OP));
    wire actual_taken = branch_taken || jump_taken;
    wire [31:0] actual_target = (idex_opcode == `INSTR_JALR_OP) ?
                                  ((forwarded_a + idex_imm) & 32'hffff_fffe) :
                                  (idex_pc + idex_imm);
    wire control_ex = idex_valid && ((idex_opcode == `INSTR_BTYPE_OP) ||
                     (idex_opcode == `INSTR_JAL_OP) ||
                     (idex_opcode == `INSTR_JALR_OP));
    wire mispredict_ex = control_ex &&
                       ((actual_taken != idex_pred_taken) ||
                        (actual_taken && idex_pred_taken &&
                         (actual_target != idex_pred_target)));
    wire [31:0] redirect_target = actual_taken ? actual_target : (idex_pc + 4);

    // IF and ID
    ControlUnit U_ControlUnit(
        .rst(rst), .clk(clk), .opcode(opcode), .funct7(funct7), .funct3(funct3),
        .rs1(rs1), .rs2(rs2), .rd(rd), .ifid_valid(ifid_valid),
        .idex_valid(idex_valid), .idex_memread(idex_memread), .idex_rd(idex_rd),
        .mispredict(mispredict_ex), .PCWrite(PCWrite), .IMEnable(IMEnable),
        .IFIDWrite(IFIDWrite), .RegWrite(dec_regwrite), .MemWrite(dec_memwrite),
        .MemRead(dec_memread), .ImmZeroExtend(dec_imm_zero),
        .UseImmediate(dec_use_imm), .ResultSrc(dec_result_src),
        .ALUControl(dec_alu_control), .DecodeValid(DecodeValid), .FlushFetch(FlushFetch),
        .HazardStall(HazardStall)
    );

    PC U_PC(.clk(clk), .rst(rst), .PCWrite(PCWrite), .NPC(NPC), .PC(PC));
    BranchPredictor U_BranchPredictor(
        .clk(clk), .rst(rst), .FetchPC(PC), .Update(control_ex),
        .UpdatePC(idex_pc), .UpdateTarget(actual_target), .ActualTaken(actual_taken),
        .Unconditional(jump_taken), .PredictTaken(fetch_pred_taken),
        .PredictTarget(fetch_pred_target));
    assign NPC = mispredict_ex ? redirect_target :
                 fetch_pred_taken ? fetch_pred_target : (PC + 32'd4);
    IM U_IM(.clk(clk), .addr(PC[11:2]), .PredTakenIn(fetch_pred_taken),
            .PredTargetIn(fetch_pred_target), .Ins(in_ins), .InsAddr(in_ins_addr),
            .PredTakenOut(im_pred_taken), .PredTargetOut(im_pred_target),
            .InsMemRW(IMEnable));
    IR U_IR(.clk(clk), .IRWrite(IFIDWrite), .Flush(FlushFetch), .rst(rst),
            .in_ins(in_ins), .in_addr(in_ins_addr), .pred_taken_in(im_pred_taken),
            .pred_target_in(im_pred_target), .out_ins(out_ins),
            .out_addr(out_ins_addr), .out_valid(ifid_valid),
            .pred_taken_out(ifid_pred_taken), .pred_target_out(ifid_pred_target));
    RF U_RF(.RR1(rs1), .RR2(rs2), .WR(writeback_rd), .WD(writeback_data), .clk(clk),
            .RFWrite(rf_write_enable), .RD1(rf_rs1_data), .RD2(rf_rs2_data));

    // ID/EX pipeline register
    IDEX U_IDEX(
        .clk(clk), .rst(rst), .valid_in(DecodeValid), .pc_in(decode_pc),
        .a_in(rf_rs1_data), .b_in(rf_rs2_data), .imm_in(decode_imm), .rs1_in(rs1), .rs2_in(rs2),
        .rd_in(rd), .funct3_in(funct3), .opcode_in(opcode), .aluop_in(dec_alu_control),
        .use_imm_in(dec_use_imm), .result_src_in(dec_result_src), .regwrite_in(dec_regwrite),
        .memwrite_in(dec_memwrite), .memread_in(dec_memread),
        .pred_taken_in(ifid_pred_taken), .pred_target_in(ifid_pred_target),
        .valid(idex_valid),
        .pc(idex_pc), .a(idex_a), .b(idex_b), .imm(idex_imm), .rs1(idex_rs1),
        .rs2(idex_rs2), .rd(idex_rd), .funct3(idex_funct3), .opcode(idex_opcode),
        .aluop(idex_aluop), .use_imm(idex_use_imm), .result_src(idex_result_src),
        .regwrite(idex_regwrite), .memwrite(idex_memwrite), .memread(idex_memread),
        .pred_taken(idex_pred_taken), .pred_target(idex_pred_target));

    // EX and EX/MEM
    ForwardingUnit U_ForwardingUnit(
        .idex_rs1(idex_rs1), .idex_rs2(idex_rs2),
        .exmem_regwrite(exmem_valid && exmem_regwrite),
        .exmem_memread(exmem_memread), .exmem_rd(exmem_rd),
        .memwb_regwrite(memwb_valid && memwb_regwrite), .memwb_rd(memwb_rd),
        .ForwardA(forward_a_select), .ForwardB(forward_b_select));

    ALU U_ALU(.A(forwarded_a), .B(alu_b), .ALUOp(idex_aluop),
              .ALU_result(alu_result));
    EXMEM U_EXMEM(
        .clk(clk), .rst(rst), .valid_in(idex_valid), .alu_in(alu_result),
        .store_in(forwarded_b), .pc4_in(idex_pc + 4), .rd_in(idex_rd),
        .opcode_in(idex_opcode), .result_src_in(idex_result_src), .regwrite_in(idex_regwrite),
        .memwrite_in(idex_memwrite), .memread_in(idex_memread), .valid(exmem_valid),
        .alu(exmem_alu), .store_data(exmem_store), .pc4(exmem_pc4), .rd(exmem_rd),
        .opcode(exmem_opcode), .result_src(exmem_result_src), .regwrite(exmem_regwrite),
        .memwrite(exmem_memwrite), .memread(exmem_memread));

    // MEM and MEM/WB
    DM U_DM(.Addr(exmem_alu[11:2]), .WD(exmem_store), .clk(clk),
            .DMCtrl(dm_write_enable), .RD(mem_read_data));
    MEMWB U_MEMWB(
        .clk(clk), .rst(rst), .valid_in(exmem_valid), .alu_in(exmem_alu),
        .pc4_in(exmem_pc4), .rd_in(exmem_rd), .opcode_in(exmem_opcode),
        .result_src_in(exmem_result_src), .regwrite_in(exmem_regwrite), .valid(memwb_valid),
        .alu(memwb_alu), .pc4(memwb_pc4), .rd(memwb_rd), .opcode(memwb_opcode),
        .result_src(memwb_result_src), .regwrite(memwb_regwrite));

    // Retire-stage signals are intentionally visible to verification code.
    wire retire_valid = memwb_valid;
    wire [6:0] retire_opcode = memwb_opcode;
endmodule
