module decode(clk, Instr, RegWriteD, ResultSrc, MemWrite, Jump, Branch, ALUControl, ExtSrc, ALUSrc, Rs1, Rs2, RdD, ImmExt);
    input clk;
    input [31:0] Instr;
    output RegWriteD, MemWrite, Jump, Branch, ALUSrc;
    output [1:0] ResultSrc;
    output [2:0] ExtSrc;
    output [3:0] ALUControl;
    output [31:0] RD1, RD2, ImmExt;
    output [4:0] Rs1, Rs2, RdD;

    wire [2:0] ImmSrc;

    extend ext(Instr[31:7], ImmSrc, ImmExt);
    controller c(Instr[6:0], Instr[14:12], Instr[30], ResultSrc, MemWrite, ALUSrc, RegWriteD, Jump, Branch, ImmSrc, ALUControl, ExtSrc);

    assign Rs1 = Instr[19:15];
    assign Rs2 = Instr[24:20];
    assign RdD = Instr[11:7];
endmodule