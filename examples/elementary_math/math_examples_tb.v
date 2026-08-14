`timescale 1 ps / 1 ps
module math_examples_tb;
    reg clk, rst;
    integer cycles, issued, drain, errors, case_id;
    integer alu_count, load_count, store_count, branch_count, jump_count;
    integer load_stalls, redirects;
    reg [1023:0] hex_file;
    riscv U_RISCV(.clk(clk), .rst(rst));

    initial begin
        cycles = 0; issued = 0; drain = -1; errors = 0; case_id = 1;
        alu_count = 0; load_count = 0; store_count = 0;
        branch_count = 0; jump_count = 0; load_stalls = 0; redirects = 0;
        if (!$value$plusargs("HEX=%s", hex_file)) hex_file = "examples/elementary_math/chicken_rabbit/program.hex";
        if (!$value$plusargs("CASE=%d", case_id)) case_id = 1;
        $readmemh(hex_file, U_RISCV.U_IM.memory);
        clk = 1'b0; rst = 1'b1; #100 rst = 1'b0;
    end
    always #50 clk = ~clk;

    task check_dm;
        input integer index; input [31:0] expected;
        begin
            if (U_RISCV.U_DM.memory[index] !== expected) begin
                $display("FAIL DM[%0d] expected=%0d got=%0d", index, expected, U_RISCV.U_DM.memory[index]);
                errors = errors + 1;
            end
        end
    endtask

    always @(posedge clk) begin
        if (!rst) begin
            cycles = cycles + 1;
            if ((drain < 0) && U_RISCV.retire_valid) begin
                issued = issued + 1;
                case (U_RISCV.retire_opcode)
                    7'b0110011, 7'b0010011: alu_count = alu_count + 1;
                    7'b0000011: load_count = load_count + 1;
                    7'b0100011: store_count = store_count + 1;
                    7'b1100011: branch_count = branch_count + 1;
                    7'b1101111, 7'b1100111: jump_count = jump_count + 1;
                endcase
            end
            if ((drain < 0) && U_RISCV.HazardStall) load_stalls = load_stalls + 1;
            if ((drain < 0) && U_RISCV.mispredict_ex) redirects = redirects + 1;

            if ((drain < 0) && (U_RISCV.U_DM.memory[47] === 32'd1)) drain = 6;
            else if (drain > 0) drain = drain - 1;

            if (drain == 0) begin
                case (case_id)
                    1: begin check_dm(16,12); check_dm(17,23); check_dm(18,35); check_dm(19,94); end
                    2: begin check_dm(16,5); check_dm(17,100); check_dm(18,25); end
                    3: begin check_dm(16,23); check_dm(17,2); check_dm(18,3); check_dm(19,2); end
                endcase
                if (errors == 0)
                    begin
                    $display("MATH_PASS case=%0d cycles=%0d retired=%0d IPC_x1000=%0d", case_id, cycles, issued, (issued*1000)/cycles);
                    $display("MATH_MIX case=%0d alu=%0d load=%0d store=%0d branch=%0d jump=%0d load_stall=%0d mispredict=%0d", case_id, alu_count, load_count, store_count, branch_count, jump_count, load_stalls, redirects);
                    end
                else $display("MATH_FAIL case=%0d errors=%0d cycles=%0d issued=%0d", case_id, errors, cycles, issued);
                $finish;
            end
            if (cycles == 3000) begin $display("MATH_TIMEOUT case=%0d", case_id); $finish; end
        end
    end
endmodule
