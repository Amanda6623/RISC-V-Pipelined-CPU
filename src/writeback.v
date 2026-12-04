module writeback(ResultSrc, ALUResult, ReadData, PCplus4, PCTarget, Result);
    input [1:0] ResultSrc;
    input [31:0] ALUResult, ReadData, PCplus4, PCTarget;
    output [31:0] Result;

    mux4 resultmux(ALUResult, ReadData, PCplus4, PCTarget, ResultSrc, Result);

endmodule
