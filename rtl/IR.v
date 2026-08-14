`timescale 1ns / 1ps
module IR(in_ins, in_addr, pred_taken_in, pred_target_in,
          clk, IRWrite, Flush, rst, out_ins, out_addr, out_valid,
          pred_taken_out, pred_target_out);
    input clk, IRWrite, Flush, rst;
    input [31:0] in_ins;
    input [11:2] in_addr;
    input pred_taken_in;
    input [31:0] pred_target_in;
    output reg [31:0] out_ins;
    output reg [11:2] out_addr;
    output reg out_valid;
    output reg pred_taken_out;
    output reg [31:0] pred_target_out;
    reg im_valid;

    always @(posedge clk) begin
        if (rst) begin
            out_ins <= 32'b0; out_addr <= 10'b0;
            out_valid <= 1'b0; im_valid <= 1'b0;
            pred_taken_out <= 1'b0; pred_target_out <= 32'b0;
        end else if (Flush) begin
            out_ins <= 32'b0; out_valid <= 1'b0;
            pred_taken_out <= 1'b0;
        end else if (IRWrite) begin
            if (im_valid) out_ins <= in_ins;
            else out_ins <= 32'b0;
            out_addr <= in_addr;
            out_valid <= im_valid;
            pred_taken_out <= im_valid && pred_taken_in;
            pred_target_out <= pred_target_in;
            im_valid <= 1'b1;
        end
    end
endmodule
