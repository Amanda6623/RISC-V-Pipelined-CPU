module alu (
    input [31:0] A, B,
    input [2:0] alucontrol,
    output reg [31:0] result,
    output [3:0] flags
    );
    wire cin, cout, V, C, N, Z;
    wire [31:0] B_new, sum;

    assign B_new = alucontrol[0] ? ~B : B;
    assign cin = alucontrol[0] ? 1 : 0;
    assign {cout, sum} = A + B_new + cin;

    always @(A, B, sum, alucontrol) begin
        case (alucontrol)
        3'b000: result = sum;           // add
        3'b001: result = sum;           // sub
        3'b010: result = A & B;         // and
        3'b011: result = A | B;         // or
        3'b100: result = (A < B) ? {31'b0, 1'b1} : 32'b0;       // sltu,
	    3'b101: result = (sum[31] ^ V) ? {31'b0, 1'b1} : 32'b0;       // slt
        3'b110: result = A << B[4:0];    // sll
        3'b111: result = A ^ B;         // xor
	default: result = 32'b0;
        endcase
    end

    assign Z = &(~result);
    assign N = result[31];
    assign C = ~alucontrol[1] & cout;
    assign V = ~(alucontrol[0] ^ A[31] ^ B[31]) & (A[31] ^ sum[31]) & (~alucontrol[1]);

    assign flags = {N, Z, C, V};

endmodule


