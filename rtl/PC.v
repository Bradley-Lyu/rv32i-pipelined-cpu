`timescale 1ns / 1ps

module PC(input clk, input rst, input PCWrite, input [31:0] NPC,
          output reg [31:0] PC);
    always @(posedge clk or posedge rst) begin
        if (rst)
            PC <= 32'h0000_2000;
        else if (PCWrite)
            PC <= NPC;
    end
endmodule
