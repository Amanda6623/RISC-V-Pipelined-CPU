module testbench();

    logic clk;
    logic reset;

    wire [31:0] WriteData;
    wire [31:0] DataAdr;
    wire MemWrite;

    logic [34:0] seen = 35'b0;
    integer test_done = 0;

    top dut(clk, reset, WriteData, DataAdr, MemWrite);

    initial begin
        $dumpfile("sim.vcd");
        $dumpvars(0, dut);

        // $monitor(
        //     "time=%0t clk=%b reset=%b WriteData=%h DataAdr=%h MemWrite=%b PC=%h InstrF=%h",
        //     $time, clk, reset, WriteData, DataAdr,
        //     MemWrite, dut.PC, dut.Instr
        // );
    end

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Reset
    initial begin
        reset = 1;
        #22;
        reset = 0;
    end

    // Check individual results
    task automatic check_result(
        input [31:0] expected,
        input integer index
    );
        begin
            if (WriteData !== expected) begin
                $display("FAIL: Address=%h Data=%h Expected=%h",
                         DataAdr, WriteData, expected);
                test_done = 1;
                $finish;
            end
            else begin
                seen[index] = 1'b1;
                $display("PASS: Address=%h Data=%h",
                         DataAdr, WriteData);
            end
        end
    endtask

    // Monitor memory writes
    always @(posedge clk) begin
        #1;

        if (!reset && MemWrite && !test_done) begin

            case (DataAdr)

                32'h00000100: check_result(32'h0000001B, 0);
                32'h00000104: check_result(32'h0000011C, 1);
                32'h00000108: check_result(32'h80FF7F01, 2);
                32'h0000010C: check_result(32'h80FF7F08, 3);

                32'h00000110: check_result(32'hFFFFFFFF, 4);
                32'h00000114: check_result(32'h00000001, 5);
                32'h00000118: check_result(32'h00000000, 6);
                32'h0000011C: check_result(32'h00000124, 7);
                32'h00000120: check_result(32'h00000127, 8);
                32'h00000124: check_result(32'h00000003, 9);

                32'h00000128: check_result(32'hFFFFFFFB, 10);
                32'h0000012C: check_result(32'h00000001, 11);
                32'h00000130: check_result(32'h00000000, 12);
                32'h00000134: check_result(32'h00000176, 13);
                32'h00000138: check_result(32'h00000123, 14);
                32'h0000013C: check_result(32'h00000003, 15);

                32'h00000140: check_result(32'h00000038, 16);
                32'h00000144: check_result(32'h0000000E, 17);
                32'h00000148: check_result(32'hFFFFFFFC, 18);

                32'h0000014C: check_result(32'h00000001, 19);
                32'h00000150: check_result(32'hFFFFFFFF, 20);
                32'h00000154: check_result(32'h00007F01, 21);
                32'h00000158: check_result(32'hFFFF80FF, 22);
                32'h0000015C: check_result(32'h000000FF, 23);
                32'h00000160: check_result(32'h000080FF, 24);
                32'h00000164: check_result(32'h80FF7F01, 25);

                32'h00000168: check_result(32'h12345000, 26);
                32'h0000016C: check_result(32'h0000111C, 27);

                32'h00000170: check_result(32'h00000194, 28);
                32'h00000174: check_result(32'h000001AC, 29);
                32'h00000178: check_result(32'h000001AC, 30);

                32'h00000184: check_result(32'h00000380, 31);
                32'h00000188: check_result(32'h00000007, 32);
                32'h0000018C: check_result(32'hFFFFFFF0, 33);

                32'h00000190: check_result(32'h00000011, 34);

                // Success marker
                32'h0000017C: begin
                    test_done = 1;

                    if (WriteData !== 32'h00000000) begin
                        $display("FAIL: Invalid success marker!");
                    end
                    else if (&seen) begin
                        $display("--------------------------------");
                        $display("ALL INSTRUCTION TESTS PASSED!");
                        $display("All 35 result checks passed.");
                        $display("All branch and jump tests passed.");
                        $display("--------------------------------");
                    end
                    else begin
                        $display("FAIL: Some result checks were missed.");
                        $display("Seen bitmap = %h", seen);
                    end

                    $finish;
                end

                // Failure handler
                32'h00000180: begin
                    test_done = 1;
                    $display("--------------------------------");
                    $display("FAIL: Incorrect branch/jump behavior!");
                    $display("Failure flag = %h", WriteData);
                    $display("--------------------------------");
                    $finish;
                end

                // Initial data memory write
                32'h00000080: begin
                    $display("Initialized data memory: %h", WriteData);
                end

                default: begin
                    test_done = 1;
                    $display("UNEXPECTED MEMORY WRITE!");
                    $display("Address=%h Data=%h", DataAdr, WriteData);
                    $finish;
                end

            endcase
        end
    end

    // Timeout
    initial begin
        #5000;

        if (!test_done) begin
            $display("TIMEOUT: Test did not complete.");
            $display("Seen bitmap = %h", seen);
        end

        $finish;
    end

endmodule