`timescale 1ps / 1ps

module jump_safety_trace_tb();
    reg clk, rst;
    integer pc_cycle_cnt;

    riscv U_RISCV(
        .clk(clk), .rst(rst)
    );

    initial begin
        pc_cycle_cnt = 0;
        $readmemh("tb/jump_safety_repro/jump_safety_repro.hex", U_RISCV.U_IM.memory);
        clk = 0;
        rst = 1;
        #100;
        rst = 0;
    end

    always #50 clk = ~clk;

    always @(posedge clk) begin
        if (rst) begin
            pc_cycle_cnt <= 0;
        end
        else if (U_RISCV.PCWrite) begin
            pc_cycle_cnt <= pc_cycle_cnt + 1;
            $display("C=%0d PC=%08x IR=%08x in=%08x x5=%08x x6=%08x x7=%08x x26=%08x x27=%08x x30=%08x NPC=%08x",
                pc_cycle_cnt,
                U_RISCV.U_PC.PC,
                U_RISCV.out_ins,
                U_RISCV.in_ins,
                U_RISCV.U_RF.register[5],
                U_RISCV.U_RF.register[6],
                U_RISCV.U_RF.register[7],
                U_RISCV.U_RF.register[26],
                U_RISCV.U_RF.register[27],
                U_RISCV.U_RF.register[30],
                U_RISCV.NPC
            );

            if (pc_cycle_cnt == 80) begin
                $finish;
            end
        end
    end
endmodule
