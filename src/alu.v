module alu (
    input [31:0] A, B,
    input [3:0] alucontrol,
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
        4'b0000: result = sum;              // add
        4'b0001: result = sum;              // sub
        4'b0010: result = A & B;            // and
        4'b0011: result = A | B;            // or
        4'b0100: result = (A < B) ? {31'b0, 1'b1} : 32'b0;              // sltu,
	    4'b0101: result = (sum[31] ^ V) ? {31'b0, 1'b1} : 32'b0;        // slt
        4'b0110: result = A << B[4:0];      // sll
        4'b0111: result = A ^ B;            // xor
        4'b1000: result = A >> B[4:0];      // srl
        4'b1001: result = $signed(A) >>> B[4:0];     // sra
	    default: result = 32'b0;
        endcase
    end

    assign Z = &(~result);
    assign N = result[31];
    assign C = ~alucontrol[1] & cout;
    assign V = ~(alucontrol[0] ^ A[31] ^ B[31]) & (A[31] ^ sum[31]) & (~alucontrol[1]);

    assign flags = {N, Z, C, V};

endmodule


