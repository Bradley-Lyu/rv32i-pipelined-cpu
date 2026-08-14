`timescale 1ns / 1ps

// Positive-edge instruction memory. Prediction metadata is registered beside
// the fetched word so it remains aligned through EX verification.
module IM(input clk, input InsMemRW, input [11:2] addr,
          input PredTakenIn, input [31:0] PredTargetIn,
          output reg [31:0] Ins, output reg [11:2] InsAddr,
          output reg PredTakenOut, output reg [31:0] PredTargetOut);
    reg [31:0] memory [0:1023];
    integer i;

    initial begin
        Ins = 32'b0;
        InsAddr = 10'b0;
        PredTakenOut = 1'b0;
        PredTargetOut = 32'b0;
        for (i = 0; i < 1024; i = i + 1)
            memory[i] = 32'b0;
    end

    always @(posedge clk) begin
        if (InsMemRW) begin
            Ins <= memory[addr];
            InsAddr <= addr;
            PredTakenOut <= PredTakenIn;
            PredTargetOut <= PredTargetIn;
        end
    end
endmodule
