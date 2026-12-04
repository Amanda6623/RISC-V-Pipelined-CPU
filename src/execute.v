module execute(clk, RD1, RD2, PC, ImmExt, ForwardAE, ForwardBE, Result, ForwardM, Jump, Branch, ALUControl, ALUSrc, funct3, PCSrc, ALUResult, WriteData, PCTarget);
    input clk;
    input [31:0] RD1, RD2, PC, ImmExt, Result, ForwardM;
    input [1:0] ForwardAE, ForwardBE;
    input Jump, Branch;
    input [2:0] funct3;
    input [3:0] ALUControl;
    input ALUSrc;
    output reg PCSrc;
    output [31:0] ALUResult, WriteData, PCTarget;

    wire [31:0] SrcA, SrcB, PCTargetCalc;
    wire [3:0] Flags;
    wire N, V, C, Z;

    assign {N, Z, C, V} = Flags;

    mux3 srcamux(RD1, Result, ForwardM, ForwardAE, SrcA);
    mux3 srcbmux1(RD2, Result, ForwardM, ForwardBE, WriteData);
    mux2 srcbmux2(WriteData, ImmExt, ALUSrc, SrcB);
    alu alu(SrcA, SrcB, ALUControl, ALUResult, Flags);
    adder pctarg(PC, ImmExt, PCTargetCalc);
    
    assign PCTarget = ALUSrc ? (ALUResult & {{31{1'b1}}, 1'b0}) : PCTargetCalc;


    always @(*) begin
        if (Jump) PCSrc = 1;
        else if (Branch) begin
            case(funct3)
                3'b000: PCSrc = Z;
                3'b001: PCSrc = ~Z;
                3'b100: PCSrc = N ^ V;
                3'b101: PCSrc = ~(N ^ V);
                3'b110: PCSrc = ~C;
                3'b111: PCSrc = C;
                default: PCSrc = 0;
            endcase
        end
        else PCSrc = 0;
    end
    
endmodule
