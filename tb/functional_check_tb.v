`timescale 1 ps / 1 ps

module riscv_sim ();
    reg clk, rst;
    integer cycle_cnt;
    integer idle_cnt;
    integer test_id;
    integer errors;
    reg [1023:0] hex_file;

    riscv U_RISCV(.clk(clk), .rst(rst));

    initial begin
        cycle_cnt = 0;
        idle_cnt = 0;
        errors = 0;
        test_id = 1;
        if (!$value$plusargs("HEX=%s", hex_file)) begin
            hex_file = "tests/functional_all.hex";
        end
        if (!$value$plusargs("TEST=%d", test_id)) begin
            test_id = 1;
        end
        $readmemh(hex_file, U_RISCV.U_IM.memory);
        clk = 1'b0;
        rst = 1'b1;
        #100 rst = 1'b0;
    end

    always #(50) clk = ~clk;

    task check_reg;
        input [4:0] reg_idx;
        input [31:0] expected;
        begin
            if (U_RISCV.U_RF.register[reg_idx] !== expected) begin
                $display("FAIL reg x%0d expected=%8h got=%8h",
                         reg_idx, expected, U_RISCV.U_RF.register[reg_idx]);
                errors = errors + 1;
            end
        end
    endtask

    task check_dm;
        input [9:0] mem_idx;
        input [31:0] expected;
        begin
            if (U_RISCV.U_DM.memory[mem_idx] !== expected) begin
                $display("FAIL DM[%0d] expected=%8h got=%8h",
                         mem_idx, expected, U_RISCV.U_DM.memory[mem_idx]);
                errors = errors + 1;
            end
        end
    endtask

    task run_checks;
        begin
            if (test_id == 1) begin
                check_reg(1,  32'h00000005);
                check_reg(2,  32'h00000007);
                check_reg(3,  32'h0000000c);
                check_reg(4,  32'h00000002);
                check_reg(5,  32'h00000005);
                check_reg(6,  32'h00000007);
                check_reg(7,  32'h00000002);
                check_reg(9,  32'h0000000a);
                check_reg(11, 32'h00000040);
                check_reg(12, 32'hfffffff0);
                check_reg(13, 32'hfffffff8);
                check_reg(14, 32'h0000000c);
                check_reg(15, 32'h00000222);
                check_reg(16, 32'h00000444);
                check_reg(17, 32'h00002058);
                check_reg(18, 32'h00000666);
                check_reg(19, 32'h00002074);
                check_reg(20, 32'h00002078);
                check_reg(22, 32'h00000123);
                check_dm(0, 32'h0000000c);
            end
            else if (test_id == 2) begin
                check_reg(1, 32'h00000010);
                check_reg(2, 32'h0000002a);
                check_reg(3, 32'h00000010);
                check_reg(4, 32'h0000002a);
                check_reg(5, 32'h00000064);
                check_reg(6, 32'h00000064);
                check_reg(7, 32'h0000002a);
                check_reg(8, 32'h0000002a);
                check_dm(4, 32'h0000002a);
                check_dm(5, 32'h00000064);
                check_dm(6, 32'h0000002a);
            end
            else if (test_id == 3) begin
                check_reg(1,  32'h00000005);
                check_reg(2,  32'h00000007);
                check_reg(3,  32'h0000000c);
                check_reg(4,  32'h00000002);
                check_reg(5,  32'h00000005);
                check_reg(6,  32'h00000007);
                check_reg(7,  32'h00000002);
                check_reg(9,  32'h0000000a);
                check_reg(11, 32'h00000040);
                check_reg(12, 32'hfffffff0);
                check_reg(13, 32'hfffffff8);
                check_reg(14, 32'h0000000c);
                check_reg(15, 32'h00000222);
                check_reg(16, 32'h00000444);
                check_reg(17, 32'h00002090);
                check_reg(18, 32'h00000666);
                check_reg(19, 32'h000020c4);
                check_reg(20, 32'h000020c8);
                check_reg(22, 32'h00000123);
                check_dm(0, 32'h0000000c);
            end
            else if (test_id == 4) begin
                check_reg(1,  32'h00000020);
                check_reg(2,  32'h00000005);
                check_reg(3,  32'h00000005);
                check_reg(4,  32'h0000000c);
                check_reg(5,  32'h0000000a);
                check_reg(6,  32'h00000028);
                check_reg(7,  32'h00000028);
                check_reg(8,  32'h00000005);
                check_reg(9,  32'h00000005);
                check_reg(10, 32'h00000005);
                check_dm(8,  32'h00000005);
                check_dm(9,  32'h00000028);
                check_dm(10, 32'h00000005);
            end
            if (errors == 0) begin
                $display("PASS test=%0d cycle=%0d PC=%8h IR=%8h",
                         test_id, cycle_cnt, U_RISCV.U_PC.PC, U_RISCV.out_ins);
            end
            else begin
                $display("FAIL test=%0d errors=%0d cycle=%0d PC=%8h IR=%8h",
                         test_id, errors, cycle_cnt, U_RISCV.U_PC.PC, U_RISCV.out_ins);
            end
        end
    endtask

    always @(posedge clk) begin
        cycle_cnt <= cycle_cnt + 1;
        if (rst) begin
            idle_cnt <= 0;
        end
        else begin
            if (U_RISCV.PCWrite) begin
                idle_cnt <= 0;
            end
            else begin
                idle_cnt <= idle_cnt + 1;
            end

            if (idle_cnt == 30) begin
                run_checks();
                $finish;
            end

            if (cycle_cnt == 600) begin
                $display("TIMEOUT test=%0d cycle=%0d PC=%8h IR=%8h",
                         test_id, cycle_cnt, U_RISCV.U_PC.PC, U_RISCV.out_ins);
                run_checks();
                $finish;
            end
        end
    end
endmodule
