module rvpipeline(clk, reset, InstrF, ReadData, RD1, RD2, InstrD, PCF, MemWriteM, ALUResultM, WriteDataM, ResultW, RegWriteW, RdW);
    input clk, reset;
    input [31:0] InstrF, ReadData, RD1, RD2;
    output [31:0] InstrD, PCF, ALUResultM, WriteDataM, ResultW;
    output MemWriteM, RegWriteW;
    output [4:0] RdW;

    // Fetch signals
    wire StallF;
    wire [31:0] PCPlus4F;       

    // Decode signals
    wire FlushD, StallD, RegWriteD, MemWriteD, JumpD, BranchD, ALUSrcD;
    wire [1:0] ResultSrcD;
    wire [2:0] ExtSrcD, ImmSrc;
    wire [3:0] ALUControlD;
    wire [4:0] Rs1D, Rs2D, RdD;
    wire [31:0] RD1D, PCD, ImmExtD, PCPlus4D;     

    // Execute Signals
    wire PCSrcE, FlushE, RegWriteE, MemWriteE, JumpE, BranchE, ALUSrcE;
    wire [1:0] ResultSrcE, ForwardAE, ForwardBE;
    wire [2:0] ExtSrcE, funct3E;
    wire [3:0] ALUControlE;
    wire [4:0] Rs1E, Rs2E, RdE;
    wire [31:0] RD1E, RD2E, PCE, ImmExtE, PCPlus4E, WriteDataE, PCTargetE, ALUResult;

    // Memory Signals
    wire RegWriteM;
    wire [1:0] ResultSrcM;
    wire [2:0] ExtSrcM;
    wire [4:0] RdM;
    wire [31:0] ReadData_result, PCPlus4M, PCTargetM, ForwardM;

    // WriteBack Signals
    wire [1:0] ResultSrcW;
    wire [31:0] ALUResultW, ReadDataW, PCPlus4W, PCTargetW; 


    // Fetch
    fetch fe(clk, reset, PCSrcE, PCTargetE, StallF, PCF, PCPlus4F);
    regFD fereg(clk, FlushD, ~StallD, InstrF, PCF, PCPlus4F, InstrD, PCD, PCPlus4D);

    // Decode
    decode de(clk, InstrD, RegWriteD, ResultSrcD, MemWriteD, JumpD, BranchD, ALUControlD, ExtSrcD, ALUSrcD, Rs1D, Rs2D, RdD, ImmExtD, ImmSrc);
    mux2 rd1src(RD1, 32'b0, (ImmSrc == 3'b100), RD1D);
    regDE dereg(clk, (FlushE | reset), RegWriteD, ResultSrcD, MemWriteD, JumpD, BranchD, ALUControlD, ExtSrcD, ALUSrcD, RD1D, RD2, PCD, Rs1D, Rs2D, RdD, ImmExtD, PCPlus4D, InstrD[14:12], RegWriteE, ResultSrcE, MemWriteE, JumpE, BranchE, ALUControlE, ExtSrcE, ALUSrcE, RD1E, RD2E, PCE, Rs1E, Rs2E, RdE, ImmExtE, PCPlus4E, funct3E);

    // Execute
    execute ex(clk, RD1E, RD2E, PCE, ImmExtE, ForwardAE, ForwardBE, ResultW, ForwardM, JumpE, BranchE, ALUControlE, ALUSrcE, funct3E, PCSrcE, ALUResult, WriteDataE, PCTargetE);
    regem exreg(clk, reset, RegWriteE, ResultSrcE, MemWriteE, ExtSrcE, ALUResult, WriteDataE, RdE, PCPlus4E, PCTargetE, RegWriteM, ResultSrcM, MemWriteM, ExtSrcM, ALUResultM, WriteDataM, RdM, PCPlus4M, PCTargetM);

    // Memory
    mux2 memmux(ALUResultM, PCTargetM, ResultSrcM[0], ForwardM);
    mem_format lwform(ExtSrcM, ALUResultM[1:0], ReadData, ReadData_result);
    regmw memreg(clk, RegWriteM, ResultSrcM, ALUResultM, ReadData_result, RdM, PCPlus4M, PCTargetM, RegWriteW, ResultSrcW, ALUResultW, ReadDataW, RdW, PCPlus4W, PCTargetW);

    // WriteBack
    writeback wr(ResultSrcW, ALUResultW, ReadDataW, PCPlus4W, PCTargetW, ResultW);

    // Hazard
    hazard haz(RegWriteW, RdW, RegWriteM, RdM, ResultSrcE[0], PCSrcE, Rs1E, Rs2E, RdE, Rs1D, Rs2D, StallF, StallD, FlushD, FlushE, ForwardAE, ForwardBE);

endmodule

