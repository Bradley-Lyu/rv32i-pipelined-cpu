`timescale 1ns / 1ps

module RF(input [4:0] RR1, input [4:0] RR2, input [4:0] WR,
          input [31:0] WD, input RFWrite, input clk,
          output [31:0] RD1, output [31:0] RD2);
    reg [31:0] register [0:31];

    always @(posedge clk) begin
        register[0] <= 32'b0;
        if (RFWrite && (WR != 5'b0))
            register[WR] <= WD;
    end

    // Same-cycle WB-to-ID bypass handles the register-file timing edge case.
    assign RD1 = (RR1 == 5'b0) ? 32'b0 :
                 (RFWrite && (WR == RR1) && (WR != 5'b0)) ? WD : register[RR1];
    assign RD2 = (RR2 == 5'b0) ? 32'b0 :
                 (RFWrite && (WR == RR2) && (WR != 5'b0)) ? WD : register[RR2];
endmodule
