`timescale 1 ps / 1 ps

module riscv_sim();
    reg clk, rst;
    integer cycle_cnt;
    integer visible_inst_cnt;
    integer hold_cnt;
    integer max_cycles;
    integer expect_i;
    integer i;
    reg [31:0] last_ir;
    reg [31:0] last_pc;
    reg [1023:0] hex_file;
    reg [1023:0] reg_exp_file;
    reg [1023:0] reg_mask_file;
    reg [1023:0] dm_exp_file;
    reg [1023:0] dm_mask_file;

    reg [31:0] exp_reg [0:31];
    reg [31:0] mask_reg [0:31];
    reg [31:0] exp_dm [0:63];
    reg [31:0] mask_dm [0:63];

    riscv U_RISCV(.clk(clk), .rst(rst));

    initial begin
        cycle_cnt = 0;
        visible_inst_cnt = 0;
        hold_cnt = 0;
        last_ir = 32'b0;
        last_pc = 32'b0;
        if (!$value$plusargs("HEX=%s", hex_file)) begin
            hex_file = "tests/random_stress/stress_case_1.hex";
        end
        if (!$value$plusargs("REGEXP=%s", reg_exp_file)) begin
            reg_exp_file = "tests/random_stress/stress_case_1_regexp.hex";
        end
        if (!$value$plusargs("REGMASK=%s", reg_mask_file)) begin
            reg_mask_file = "tests/random_stress/stress_case_1_regmask.hex";
        end
        if (!$value$plusargs("DMEXP=%s", dm_exp_file)) begin
            dm_exp_file = "tests/random_stress/stress_case_1_dmexp.hex";
        end
        if (!$value$plusargs("DMMASK=%s", dm_mask_file)) begin
            dm_mask_file = "tests/random_stress/stress_case_1_dmmask.hex";
        end
        if (!$value$plusargs("MAXCYC=%d", max_cycles)) begin
            max_cycles = 1000;
        end
        if (!$value$plusargs("EXPECTI=%d", expect_i)) begin
            expect_i = 0;
        end
        $readmemh(hex_file, U_RISCV.U_IM.memory);
        $readmemh(reg_exp_file, exp_reg);
        $readmemh(reg_mask_file, mask_reg);
        $readmemh(dm_exp_file, exp_dm);
        $readmemh(dm_mask_file, mask_dm);
        clk = 1'b0;
        rst = 1'b1;
        #100 rst = 1'b0;
    end

    always #(50) clk = ~clk;

    function done_match;
        input dummy;
        integer j;
        begin
            done_match = 1'b1;
            for (j = 0; j < 32; j = j + 1) begin
                if (mask_reg[j] != 32'b0) begin
                    if (U_RISCV.U_RF.register[j] !== exp_reg[j]) begin
                        done_match = 1'b0;
                    end
                end
            end
            for (j = 0; j < 64; j = j + 1) begin
                if (mask_dm[j] != 32'b0) begin
                    if (U_RISCV.U_DM.memory[j] !== exp_dm[j]) begin
                        done_match = 1'b0;
                    end
                end
            end
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            cycle_cnt <= 0;
            visible_inst_cnt <= 0;
            hold_cnt = 0;
            last_ir = 32'b0;
            last_pc = 32'b0;
        end
        else begin
            cycle_cnt <= cycle_cnt + 1;

            #1;
            if (U_RISCV.out_ins != last_ir) begin
                last_ir = U_RISCV.out_ins;
                last_pc = U_RISCV.U_PC.PC;
                if (U_RISCV.out_ins == 32'b0) begin
                    hold_cnt = 0;
                end
                else begin
                    visible_inst_cnt = visible_inst_cnt + 1;
                    hold_cnt = 1;
                end
            end
            else if (U_RISCV.out_ins != 32'b0) begin
                hold_cnt = hold_cnt + 1;
            end

            if (done_match(1'b0)) begin
                $display("DONE_MATCH cycle=%0d visible_I=%0d expect_I=%0d PC=%8h IR=%8h",
                         cycle_cnt, visible_inst_cnt, expect_i,
                         U_RISCV.U_PC.PC, U_RISCV.out_ins);
                $finish;
            end

            if (cycle_cnt == max_cycles) begin
                $display("TIMEOUT cycle=%0d visible_I=%0d expect_I=%0d PC=%8h IR=%8h",
                         cycle_cnt, visible_inst_cnt, expect_i,
                         U_RISCV.U_PC.PC, U_RISCV.out_ins);
                $finish;
            end
        end
    end
endmodule
