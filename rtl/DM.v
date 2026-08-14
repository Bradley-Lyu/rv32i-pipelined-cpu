`timescale 1ns / 1ps

module DM(input [11:2] Addr, input [31:0] WD, input clk,
          input DMCtrl, output reg [31:0] RD);
    reg [31:0] memory [0:1023];

    always @(posedge clk) begin
        if (DMCtrl)
            memory[Addr] <= WD;
        else
            RD <= memory[Addr];
    end
endmodule
