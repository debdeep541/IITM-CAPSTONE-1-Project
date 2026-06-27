// ============================================================
// Module    : tb_wallace_tree_mult_8x8
// Project   : Capstone Project 1 – IITM Pravartak VLSI Program
// Description: Self-checking testbench for 8x8 Pipelined
//              Wallace Tree Multiplier.
//              - Tests all 256*256 = 65536 combinations (exhaustive)
//              - Also runs 1000 random test cases as required
//              - Accounts for 3-cycle pipeline latency
//              - Displays pass/fail summary
//              - Generates waveform dump
// ============================================================

`timescale 1ns/1ps

module tb_wallace_tree_mult_8x8;

    // -------------------------------------------------------
    // DUT Signals
    // -------------------------------------------------------
    reg         clk;
    reg         rst_n;
    reg  [7:0]  a;
    reg  [7:0]  b;
    wire [15:0] p;
    wire        valid_out;

    // -------------------------------------------------------
    // Instantiate DUT
    // -------------------------------------------------------
    wallace_tree_mult_8x8 dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .a        (a),
        .b        (b),
        .p        (p),
        .valid_out(valid_out)
    );

    // -------------------------------------------------------
    // Clock Generation: 50 MHz → period = 20 ns
    // -------------------------------------------------------
    initial clk = 0;
    always #10 clk = ~clk;

    // -------------------------------------------------------
    // Waveform Dump
    // -------------------------------------------------------
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_wallace_tree_mult_8x8);
    end

    // -------------------------------------------------------
    // Pipeline latency tracking
    // We shift inputs through a 3-deep FIFO so we can compare
    // DUT output against the correct expected value.
    // -------------------------------------------------------
    integer PIPELINE_DEPTH = 3;

    reg [7:0] a_pipe [0:2];
    reg [7:0] b_pipe [0:2];
    reg       valid_pipe [0:2];

    // -------------------------------------------------------
    // Scoreboard counters
    // -------------------------------------------------------
    integer total_tests;
    integer pass_count;
    integer fail_count;

    // -------------------------------------------------------
    // Random seed
    // -------------------------------------------------------
    integer seed;

    // -------------------------------------------------------
    // Task: apply_input
    // -------------------------------------------------------
    task apply_input;
        input [7:0] in_a, in_b;
        begin
            @(posedge clk);
            #1;   // small setup margin
            a = in_a;
            b = in_b;
        end
    endtask

    // -------------------------------------------------------
    // Shift pipeline tracking registers on every clock
    // -------------------------------------------------------
    always @(posedge clk) begin
        a_pipe[0]     <= a;
        b_pipe[0]     <= b;
        valid_pipe[0] <= 1'b1;

        a_pipe[1]     <= a_pipe[0];
        b_pipe[1]     <= b_pipe[0];
        valid_pipe[1] <= valid_pipe[0];

        a_pipe[2]     <= a_pipe[1];
        b_pipe[2]     <= b_pipe[1];
        valid_pipe[2] <= valid_pipe[1];
    end

    // -------------------------------------------------------
    // Main test sequence
    // -------------------------------------------------------
    integer i, j;
    reg [15:0] expected;
    reg [7:0]  rand_a, rand_b;

    initial begin
        // Initialize
        rst_n       = 0;
        a           = 0;
        b           = 0;
        total_tests = 0;
        pass_count  = 0;
        fail_count  = 0;
        seed        = 42;

        // Initialize pipeline tracking
        a_pipe[0] = 0; a_pipe[1] = 0; a_pipe[2] = 0;
        b_pipe[0] = 0; b_pipe[1] = 0; b_pipe[2] = 0;
        valid_pipe[0] = 0; valid_pipe[1] = 0; valid_pipe[2] = 0;

        // Reset for 4 cycles
        repeat (4) @(posedge clk);
        #1;
        rst_n = 1;

        // ===================================================
        // TEST BLOCK 1: Corner / Boundary Cases
        // ===================================================
        $display("\n============================================");
        $display("  TEST BLOCK 1: Corner / Boundary Cases");
        $display("============================================");

        apply_input(8'h00, 8'h00);
        apply_input(8'hFF, 8'hFF);
        apply_input(8'h01, 8'h01);
        apply_input(8'hFF, 8'h00);
        apply_input(8'h00, 8'hFF);
        apply_input(8'h55, 8'hAA);
        apply_input(8'hAA, 8'h55);
        apply_input(8'h80, 8'h80);

        // Flush pipeline (3 extra clocks after last input)
        repeat (3) @(posedge clk);

        // ===================================================
        // TEST BLOCK 2: Exhaustive 256x256 Test
        // ===================================================
        $display("\n============================================");
        $display("  TEST BLOCK 2: Exhaustive 8x8 Test");
        $display("  (all 65536 input combinations)");
        $display("============================================");

        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                apply_input(i[7:0], j[7:0]);
            end
        end

        // Flush pipeline
        repeat (3) @(posedge clk);

        // ===================================================
        // TEST BLOCK 3: 1000 Pseudo-random Cases
        // ===================================================
        $display("\n============================================");
        $display("  TEST BLOCK 3: 1000 Pseudo-random Cases");
        $display("============================================");

        repeat (1000) begin
            rand_a = $random(seed) & 8'hFF;
            rand_b = $random(seed) & 8'hFF;
            apply_input(rand_a, rand_b);
        end

        // Flush pipeline
        repeat (3) @(posedge clk);

        // ===================================================
        // Summary
        // ===================================================
        $display("\n============================================");
        $display("  SIMULATION COMPLETE – PASS/FAIL SUMMARY");
        $display("============================================");
        $display("  Total Tests : %0d", total_tests);
        $display("  PASSED      : %0d", pass_count);
        $display("  FAILED      : %0d", fail_count);
        if (fail_count == 0)
            $display("  RESULT      : *** ALL TESTS PASSED *** ");
        else
            $display("  RESULT      : *** %0d TEST(S) FAILED *** ", fail_count);
        $display("============================================\n");

        #20;
        $finish;
    end

    // -------------------------------------------------------
    // Output checker: runs combinationally every clock cycle
    // Checks DUT output against expected value using latency
    // pipeline registers.
    // -------------------------------------------------------
    always @(posedge clk) begin
        if (rst_n && valid_out && valid_pipe[2]) begin
            expected    = a_pipe[2] * b_pipe[2];
            total_tests = total_tests + 1;

            if (p === expected) begin
                pass_count = pass_count + 1;
                // Uncomment below for verbose passing output:
                // $display("[PASS] a=%0h b=%0h | expected=%0h got=%0h",
                //          a_pipe[2], b_pipe[2], expected, p);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] a=%0h b=%0h | expected=0x%04h got=0x%04h",
                         a_pipe[2], b_pipe[2], expected, p);
            end
        end
    end

endmodule
