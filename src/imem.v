module imem(
	input clk, we,
	input [31:0] a, wd,
	output [31:0] rd
);
	
	reg [31:0] RAM [0:127];

`ifndef SYNTHESIS
	initial begin
		$readmemh("../src/test_instr.txt", RAM);
	end
`endif

	assign rd = RAM[a[31:2]];

	always @(posedge clk) begin
		if (we)
			RAM[a[31:2]] <= wd;
	end
endmodule                
