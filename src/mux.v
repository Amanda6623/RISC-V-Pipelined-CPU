module mux2 (input [31:0] d0, d1,
            input s,
            output [31:0] y);
     assign y = s ? d1 : d0;
endmodule



module mux3 (input [31:0] d0, d1, d2,
            input [1:0] s,
            output [31:0] y);
     assign y = s[1] ? d2 : (s[0] ? d1 : d0);
endmodule


module mux4 (input [31:0] d0, d1, d2, d3, 
            input [1:0] s,
            output [31:0] y);
     assign y = s[1] ? (s[0] ? d3 : d2) : (s[0] ? d1 : d0);
endmodule