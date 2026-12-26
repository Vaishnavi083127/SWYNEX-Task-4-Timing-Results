
`timescale 1ns/1ps

module tb_constraint_violation;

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

    // 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // T03: Synthetic invalid control input
    initial begin
        $display("--------------------------------");
        $display("T03: CONSTRAINT VIOLATION TEST");
        $display("--------------------------------");

        // Initialize inputs
        reset = 1;
        enable = 0;
        input_a = 0;
        input_b = 0;

        #12;
        reset = 0;

        // Apply unknown value to enable
        enable = 1'bx;
        input_a = 1;
        input_b = 1;

        // Wait for active clock edge
        @(posedge clk);
        #1;

        $display("Test input: enable = X");
        $display("Expected Y = 0 or X (depending on control handling)");
        $display("Observed Y = %b", y);

        if (y === 1'b0)
            $display("OBSERVED: Output remained LOW");
        else if (y === 1'bx)
            $display("OBSERVED: Unknown value propagated");
        else
            $display("OBSERVED: Output = %b", y);

        $display("--------------------------------");
        $finish;
    end

endmodule
