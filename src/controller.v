module controller(input [6:0] op,
                    input [2:0] funct3,
                    input funct7b5,
                    output [1:0] ResultSrc,
                    output MemWrite, ALUSrc, RegWrite, Jump, Branch,
                    output [2:0] ImmSrc,
                    output [3:0] ALUControl,
                    output [2:0] ExtSrc);
    wire [1:0] ALUOp;

    maindec md(op, funct3, ResultSrc, MemWrite, Branch, ALUSrc, RegWrite, Jump, ImmSrc, ALUOp, ExtSrc);
    aludec ad(op[5], funct3, funct7b5, ALUOp, ALUControl);

endmodule




