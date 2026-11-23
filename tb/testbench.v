
module testbench();
    reg              clk;
    reg              reset;
    wire [31:0]      WriteData, DataAdr;
    wire             MemWrite;

    top dut(clk, reset, WriteData, DataAdr, MemWrite);

    reg [31:0] expected [0:23];
    integer test_num;

    initial begin
        $dumpfile("sim.vcd");
        $dumpvars(0, dut);

        $monitor(
            "time=%0t clk=%b reset=%b WriteData=%h DataAdr=%h MemWrite=%b PC=%h InstrF=%h",
            $time, clk, reset, WriteData, DataAdr,
            MemWrite, dut.PC, dut.Instr
        );
    end

    // Expected results
    initial begin
        expected[0]  = 32'hFFFFFFFF;
        expected[1]  = 32'h00000001;
        expected[2]  = 32'h00000010;
        expected[3]  = 32'h00000001;
        expected[4]  = 32'h00000000;
        expected[5]  = 32'hFFFFFFAA;
        expected[6]  = 32'h00000123;
        expected[7]  = 32'h00000023;
        expected[8]  = 32'h00000011;
        expected[9]  = 32'hFFFFFFF1;
        expected[10] = 32'h00010000;
        expected[11] = 32'h00000001;
        expected[12] = 32'h00000000;
        expected[13] = 32'hFFFFFFFE;
        expected[14] = 32'h00000011;
        expected[15] = 32'h00000001;

        expected[16] = 32'hFFFFFF80;
        expected[17] = 32'hFFFF80FF;
        expected[18] = 32'h80FF7F01;
        expected[19] = 32'h00000080;
        expected[20] = 32'h000080FF;

        expected[21] = 32'h0000002A;
        expected[22] = 32'h00000088;
        expected[23] = 32'h00000007;

        test_num = 0;
    end

    // Reset
    initial begin
        clk = 0;
        reset = 1;
        #22;
        reset = 0;
    end

    // Clock
    always begin
        #5 clk = ~clk;
    end

    // Automatic result checking
    always @(posedge clk) begin
        if (!reset && MemWrite === 1'b1) begin

            // Ignore initialization store at 0x80
            if (DataAdr >= 32'h00000100 &&
                DataAdr <= 32'h0000015C) begin

                if (test_num > 23) begin
                    $display("SIMULATION FAILED: Too many writes");
                    $finish;
                end

                // Check address
                if (DataAdr !== (32'h00000100 + test_num * 4)) begin
                    $display("SIMULATION FAILED: Wrong address");
                    $display("Test number: %0d", test_num);
                    $display("Expected address: %h",
                             32'h00000100 + test_num * 4);
                    $display("Actual address: %h", DataAdr);
                    $finish;
                end

                // Check data
                if (WriteData !== expected[test_num]) begin
                    $display("SIMULATION FAILED: Wrong data");
                    $display("Test number: %0d", test_num);
                    $display("Address: %h", DataAdr);
                    $display("Expected: %h", expected[test_num]);
                    $display("Actual:   %h", WriteData);
                    $finish;
                end

                $display("PASS: Test %0d | Address=%h | Data=%h",
                         test_num, DataAdr, WriteData);

                test_num = test_num + 1;

                if (test_num == 24) begin
                    $display("--------------------------------");
                    $display("SIMULATION SUCCEEDED!");
                    $display("All 24 result checks passed.");
                    $display("--------------------------------");
                    $finish;
                end
            end
        end
    end

    // Timeout
    initial begin
        #2000;
        if (test_num != 24)
            $display("SIMULATION FAILED: Only %0d/24 results checked",
                     test_num);
        $finish;
    end

endmodule
