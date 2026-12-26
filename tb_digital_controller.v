
`timescale 1ns/1ps

module tb_digital_controller;

    reg clk;
    reg reset;
    reg enable;
    reg input_a;
    reg input_b;

    wire y;

    integer total;
    integer errors;
    integer fd;

    time test_start;
    time test_end;
    time elapsed_time;

    // DUT instantiation
    digital_controller dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .input_a(input_a),
        .input_b(input_b),
        .y(y)
    );

    // Clock generation: 10 ns period, 100 MHz
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Apply inputs and check output
    task apply_and_check;
        input integer id;
        input r, e, a, b, expected;

        begin
            @(negedge clk);

            reset   = r;
            enable  = e;
            input_a = a;
            input_b = b;

            @(posedge clk);
            #1;

            total = total + 1;

            if (y === expected) begin
                $display(
                    "PASS: T%02d Expected=%b Observed=%b Time=%0t",
                    id, expected, y, $time
                );

                if (fd != 0)
                    $fdisplay(fd,
                        "T%02d,%b,%b,%b,%b,%b,%b,%0t,PASS",
                        id, r, e, a, b, expected, y, $time
                    );
            end
            else begin
                errors = errors + 1;

                $display(
                    "FAIL: T%02d Expected=%b Observed=%b Time=%0t",
                    id, expected, y, $time
                );

                if (fd != 0)
                    $fdisplay(fd,
                        "T%02d,%b,%b,%b,%b,%b,%b,%0t,FAIL",
                        id, r, e, a, b, expected, y, $time
                    );
            end
        end
    endtask

    // Main simulation
    initial begin

        // Display simulation time in ns
        $timeformat(-9, 0, " ns", 10);

        // Initialize variables
        total        = 0;
        errors       = 0;
        test_start   = 0;
        test_end     = 0;
        elapsed_time = 0;
        fd           = 0;

        reset   = 1'b1;
        enable  = 1'b0;
        input_a = 1'b0;
        input_b = 1'b0;

        // Create CSV in Task 4 Simulation_Results folder
        fd = $fopen(
            "C:/Users/charl/OneDrive/Pictures/Saved Pictures/Documents/Desktop/SWYNEX VLSI INTERNSHIP/SWYNEX_Task_04/Simulation_Results/Task4_Timing_Results.csv",
            "w"
        );

        if (fd == 0)
            $display("WARNING: CSV could not be created. Simulation will continue.");
        else begin
            $display("CSV file opened successfully.");

            $fdisplay(fd,
                "Test,Reset,Enable,Input_A,Input_B,Expected,Observed,Time_ns,Status"
            );
        end

        // Waveform dump
        $dumpfile("Task4_digital_controller.vcd");
        $dumpvars(0, tb_digital_controller);

        // Initial asynchronous reset
        repeat (2) @(posedge clk);
        #1;

        @(negedge clk);
        reset = 1'b0;

        test_start = $time;

        $display("--------------------------------");
        $display("TASK 4 DIGITAL CONTROLLER SIMULATION");
        $display("CLOCK PERIOD    : 10 ns");
        $display("CLOCK FREQUENCY : 100 MHz");
        $display("--------------------------------");

        // T01 to T04
        apply_and_check(1,  0,0,0,0,0);
        apply_and_check(2,  0,0,0,1,0);
        apply_and_check(3,  0,0,1,0,0);
        apply_and_check(4,  0,0,1,1,0);

        // T05 to T08
        apply_and_check(5,  0,1,0,0,0);
        apply_and_check(6,  0,1,0,1,0);
        apply_and_check(7,  0,1,1,0,0);
        apply_and_check(8,  0,1,1,1,1);

        // T09 to T12
        apply_and_check(9,  1,0,0,0,0);
        apply_and_check(10, 1,0,0,1,0);
        apply_and_check(11, 1,0,1,0,0);
        apply_and_check(12, 1,0,1,1,0);

        // T13 to T16
        apply_and_check(13, 1,1,0,0,0);
        apply_and_check(14, 1,1,0,1,0);
        apply_and_check(15, 1,1,1,0,0);
        apply_and_check(16, 1,1,1,1,0);

        // Timing calculations
        test_end = $time;
        elapsed_time = test_end - test_start;

        // Display timing summary
        $display("--------------------------------");
        $display("SIMULATION TIMING RESULTS");
        $display("START TIME   : %0t", test_start);
        $display("END TIME     : %0t", test_end);
        $display("ELAPSED TIME : %0t", elapsed_time);

        // Display test summary
        $display("--------------------------------");
        $display("TOTAL TESTS  : %0d", total);
        $display("PASSED TESTS : %0d", total-errors);
        $display("ERRORS       : %0d", errors);

        if (fd != 0) begin
            $fdisplay(fd, "TOTAL TESTS,%0d", total);
            $fdisplay(fd, "PASSED TESTS,%0d", total-errors);
            $fdisplay(fd, "ERRORS,%0d", errors);
            $fdisplay(fd, "START TIME,%0t", test_start);
            $fdisplay(fd, "END TIME,%0t", test_end);
            $fdisplay(fd, "ELAPSED TIME,%0t", elapsed_time);
        end

        if (errors == 0) begin
            $display("ALL_TESTS_PASSED");
            if (fd != 0)
                $fdisplay(fd, "FINAL STATUS,PASS");
        end
        else begin
            $display("SOME_TESTS_FAILED");
            if (fd != 0)
                $fdisplay(fd, "FINAL STATUS,FAIL");
        end

        $display("--------------------------------");

        if (fd != 0)
            $fclose(fd);

        #10;
        $finish;

    end

endmodule
