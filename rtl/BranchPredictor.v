`timescale 1ns / 1ps
// 16-entry direct-mapped BTB with a two-bit saturating direction counter.
// This is a small textbook dynamic predictor: prediction occurs in IF and
// architectural correctness is guaranteed by EX-stage verification.
module BranchPredictor(
    input clk, input rst, input [31:0] FetchPC,
    input Update, input [31:0] UpdatePC, input [31:0] UpdateTarget,
    input ActualTaken, input Unconditional,
    output PredictTaken, output [31:0] PredictTarget
);
    reg valid [0:15];
    reg [25:0] tag [0:15];
    reg [31:0] target [0:15];
    reg [1:0] counter [0:15];
    integer i;
    wire [3:0] fetch_index = FetchPC[5:2];
    wire [3:0] update_index = UpdatePC[5:2];
    wire hit = valid[fetch_index] && (tag[fetch_index] == FetchPC[31:6]);

    assign PredictTaken = hit && counter[fetch_index][1];
    assign PredictTarget = target[fetch_index];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i=0; i<16; i=i+1) begin
                valid[i] <= 1'b0;
                counter[i] <= 2'b01;
            end
        end else if (Update) begin
            valid[update_index] <= 1'b1;
            tag[update_index] <= UpdatePC[31:6];
            target[update_index] <= UpdateTarget;
            if (!valid[update_index] || (tag[update_index] != UpdatePC[31:6]))
                counter[update_index] <= Unconditional ? 2'b11 :
                                         ActualTaken ? 2'b10 : 2'b01;
            else if (Unconditional)
                counter[update_index] <= 2'b11;
            else if (ActualTaken) begin
                if (counter[update_index] != 2'b11)
                    counter[update_index] <= counter[update_index] + 2'b01;
            end else begin
                if (counter[update_index] != 2'b00)
                    counter[update_index] <= counter[update_index] - 2'b01;
            end
        end
    end
endmodule
