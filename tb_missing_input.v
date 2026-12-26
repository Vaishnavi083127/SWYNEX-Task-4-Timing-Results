
`timescale 1ns/1ps

module tb_missing_input;

    reg clk;
    reg reset;
    reg enable;
    reg input_a;
    reg input_b;
    wire y;

    // Instantiate Digital Controller
    digital_controller dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .input_a(input_a),
        .input_b(input_b),
        .y(y)
    );

    // 10 ns clock period (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // T02: Missing/unknown input test
    initial begin
        $display("--------------------------------");
        $display("T02: MISSING INPUT VALIDATION");
        $display("--------------------------------");

        // Apply reset
        reset = 1;
        enable = 0;
        input_a = 0;
        input_b = 0;

        #12;
        reset = 0;

        // Apply unknown input
        enable = 1;
        input_a = 1;
        input_b = 1'bx;

        // Wait for next positive clock edge
        @(posedge clk);
        #1;

        $display("Expected Y = X");
        $display("Observed Y = %b", y);

        if (y === 1'bx)
            $display("PASS: Unknown input propagated to output Y");
        else
            $display("FAIL: Expected X, observed %b", y);

        $display("--------------------------------");
        $finish;
    end

endmodule
