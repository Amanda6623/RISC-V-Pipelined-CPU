module mem_format(funct3, address, data, formatted_data);
    input [1:0] address;
    input [2:0] funct3;
    input [31:0] data;
    output reg [31:0] formatted_data;

    always @(*) begin
        case(funct3)
            3'b000: formatted_data = (address == 2'b00) ? {{24{data[7]}}, data[7:0]} :      // sign extend lowest byte
                                     (address == 2'b01) ? {{24{data[15]}}, data[15:8]} :    // sign extend 2nd lowest byte
                                     (address == 2'b10) ? {{24{data[23]}}, data[23:16]} :   // sign extend 2nd highest byte
                                     {{24{data[31]}}, data[31:24]};                         // sign extend highest byte
            3'b001: formatted_data = (address[1] == 1'b0) ? {{16{data[15]}}, data[15:0]} :     // sign extend lower half-word
                                     {{16{data[31]}}, data[31:16]};     // sign extend higher half-word
            3'b010: formatted_data = data;
            3'b100: formatted_data = (address == 2'b00) ? {24'b0, data[7:0]} :              // zero extend lowest byte
                                     (address == 2'b01) ? {24'b0, data[15:8]} :             // zero extend 2nd lowest byte
                                     (address == 2'b10) ? {24'b0, data[23:16]} :            // zero extend 2nd highest byte
                                     {24'b0, data[31:24]};                                  // zero extend highest byte
            3'b101: formatted_data = (address[1] == 1'b0) ? {16'b0, data[15:0]} :              // zero extend lower half-word
                                     {16'b0, data[31:16]};              // zero extend higher half-word
            default: formatted_data = data;
        endcase
    end
endmodule