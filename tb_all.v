`timescale 1ns / 1ps

module tb_error_checker;

    reg clk;
    reg rst_n;
    reg [15:0] data_in;

    reg enable_one;
    wire [15:0] one_bit_data;
    wire [15:0] one_bit_mask;

    reg enable_random;
    wire [15:0] random_data;
    wire [15:0] random_mask;

    wire parity_error_one;
    wire parity_error_random;

    wire [15:0] crc_generated;
    wire [15:0] crc_one;
    wire [15:0] crc_random;
    wire [15:0] crc_no_error;

    wire crc_error_one;
    wire crc_error_random;
    wire crc_error_no_error;

    // 100 MHz test clock: 10 ns period
    always #5 clk = ~clk;

    // ------------------------------------------------------------
    // ERROR INJECTORS
    // ------------------------------------------------------------

    single_bit_error_injector U_ONE_BIT (
        .clk        (clk),
        .rst_n      (rst_n),
        .enable     (enable_one),
        .data_in    (data_in),
        .data_out   (one_bit_data),
        .error_mask (one_bit_mask)
    );

    random_bit_error_injector U_RANDOM (
        .clk        (clk),
        .rst_n      (rst_n),
        .enable     (enable_random),
        .data_in    (data_in),
        .data_out   (random_data),
        .error_mask (random_mask)
    );

    // ------------------------------------------------------------
    // PARITY CHECKERS
    // ------------------------------------------------------------

    Parity_bit P_ONE (
        .data_in      (data_in),
        .data_out     (one_bit_data),
        .parity_error (parity_error_one)
    );

    Parity_bit P_RANDOM (
        .data_in      (data_in),
        .data_out     (random_data),
        .parity_error (parity_error_random)
    );

    // ------------------------------------------------------------
    // CRC GENERATOR
    // ------------------------------------------------------------

    crc16_generate #(
        .crc_poly(16'h1201),
        .crc_init(16'h0000)
    ) CRC_GEN (
        .data_in       (data_in),
        .crc_generated (crc_generated)
    );

    // ------------------------------------------------------------
    // CRC CHECKER FOR ONE-BIT ERROR
    // ------------------------------------------------------------

    crc16_checker #(
        .crc_poly(16'h1201),
        .crc_init(16'h0000)
    ) CRC_CHECK_ONE (
        .data_out       (one_bit_data),
        .crc_generated  (crc_generated),
        .calculated_crc (crc_one),
        .crc_error      (crc_error_one)
    );

    // ------------------------------------------------------------
    // CRC CHECKER FOR RANDOM ERROR
    // ------------------------------------------------------------

    crc16_checker #(
        .crc_poly(16'h1201),
        .crc_init(16'h0000)
    ) CRC_CHECK_RANDOM (
        .data_out       (random_data),
        .crc_generated  (crc_generated),
        .calculated_crc (crc_random),
        .crc_error      (crc_error_random)
    );

    // ------------------------------------------------------------
    // CRC CHECKER FOR NO-ERROR CASE
    // ------------------------------------------------------------

    crc16_checker #(
        .crc_poly(16'h1201),
        .crc_init(16'h0000)
    ) CRC_CHECK_NO_ERROR (
        .data_out       (data_in),
        .crc_generated  (crc_generated),
        .calculated_crc (crc_no_error),
        .crc_error      (crc_error_no_error)
    );

    // ------------------------------------------------------------
    // FUNCTION: count changed bits
    // ------------------------------------------------------------

    function integer count_changed_bits;
        input [15:0] original;
        input [15:0] corrupted;
        integer i;
        begin
            count_changed_bits = 0;
            for (i = 0; i < 16; i = i + 1) begin
                if (original[i] != corrupted[i])
                    count_changed_bits = count_changed_bits + 1;
            end
        end
    endfunction

    // ------------------------------------------------------------
    // TEST 1: RESET
    // ------------------------------------------------------------

    task test_reset;
        begin
            $display("");
            $display("==============================================");
            $display("TEST 1 : RESET");
            $display("==============================================");

            rst_n = 1'b0;

            // Allow asynchronous reset to propagate through timing model.
            #2;

            if (one_bit_mask !== 16'h0000)
                $fatal(1, "FAIL: 1-bit injector reset failed");

            if (random_mask !== 16'h0000)
                $fatal(1, "FAIL: Random injector reset failed");

            $display("PASS: Reset correctly initializes injectors");

            // Keep reset asserted for a complete clock interval.
            #8;
            rst_n = 1'b1;

            // Give reset release and combinational logic time to settle.
            #2;
        end
    endtask

    // ------------------------------------------------------------
    // TEST 2: ONE-BIT ERROR
    // ------------------------------------------------------------

    task test_one_bit_error;
        integer changed_bits;
        begin
            $display("");
            $display("==============================================");
            $display("TEST 2 : ONE-BIT ERROR INJECTION");
            $display("==============================================");

            enable_one = 1'b1;

            // Error injection happens on this rising edge.
            @(posedge clk);

            // IMPORTANT:
            // Do not sample immediately after the rising edge.
            // Post-synthesis timing simulation has clock-to-Q,
            // routing and combinational propagation delays.
            // Waiting for the next falling edge gives the CRC
            // combinational network half a clock cycle to settle.
            @(negedge clk);

            enable_one = 1'b0;

            changed_bits = count_changed_bits(data_in, one_bit_data);

            $display("Original Data : %h", data_in);
            $display("Error Mask    : %h", one_bit_mask);
            $display("Corrupted Data: %h", one_bit_data);
            $display("Changed Bits  : %0d", changed_bits);
            $display("Calculated CRC: %h", crc_one);
            $display("Generated CRC : %h", crc_generated);

            if (changed_bits != 1)
                $fatal(1, "FAIL: 1-bit injector changed %0d bits", changed_bits);

            $display("PASS: Exactly ONE bit was flipped");

            if (count_changed_bits(16'h0000, one_bit_mask) != 1)
                $fatal(1, "FAIL: Error mask does not contain exactly one bit");

            $display("PASS: Error mask contains exactly ONE bit");

            if ((data_in ^ one_bit_data) !== one_bit_mask)
                $fatal(1, "FAIL: 1-bit error mask does not match corruption");

            $display("PASS: Error mask matches actual corruption");

            if (parity_error_one !== 1'b1)
                $fatal(1, "FAIL: Parity did not detect 1-bit error");

            $display("PASS: Parity detected 1-bit error");

            if (crc_error_one !== 1'b1)
                $fatal(1, "FAIL: CRC did not detect 1-bit error");

            $display("PASS: CRC detected 1-bit error");
        end
    endtask

    // ------------------------------------------------------------
    // TEST 3: RANDOM MULTI-BIT ERROR
    // ------------------------------------------------------------

    task test_random_error;
        integer changed_bits;
        begin
            $display("");
            $display("==============================================");
            $display("TEST 3 : RANDOM MULTI-BIT ERROR");
            $display("==============================================");

            enable_random = 1'b1;

            // Error injection happens on this rising edge.
            @(posedge clk);

            // Allow synthesized combinational logic to settle.
            @(negedge clk);

            enable_random = 1'b0;

            changed_bits = count_changed_bits(data_in, random_data);

            $display("Original Data : %h", data_in);
            $display("Error Mask    : %h", random_mask);
            $display("Corrupted Data: %h", random_data);
            $display("Changed Bits  : %0d", changed_bits);
            $display("Calculated CRC: %h", crc_random);
            $display("Generated CRC : %h", crc_generated);

            if (changed_bits == 0)
                $fatal(1, "FAIL: Random injector produced no error");

            $display("PASS: Random injector changed %0d bit(s)", changed_bits);

            if ((data_in ^ random_data) !== random_mask)
                $fatal(1, "FAIL: Random error mask does not match corrupted data");

            $display("PASS: Random error mask matches corruption");

            if ((changed_bits % 2) == 1) begin
                if (parity_error_random !== 1'b1)
                    $fatal(1, "FAIL: Parity should detect odd-bit error");

                $display("PASS: Parity detected odd-number-of-bit error");
            end
            else begin
                if (parity_error_random !== 1'b0)
                    $fatal(1, "FAIL: Parity result incorrect for even-bit error");

                $display("PASS: Parity correctly shows even-bit error is undetected");
            end

            if (crc_error_random !== 1'b1)
                $fatal(1, "FAIL: CRC did not detect random error");

            $display("PASS: CRC detected random error");
        end
    endtask

    // ------------------------------------------------------------
    // TEST 4: NO-ERROR CRC CHECK
    // ------------------------------------------------------------

    task test_no_error_crc;
        begin
            $display("");
            $display("==============================================");
            $display("TEST 4 : NO-ERROR CRC CHECK");
            $display("==============================================");

            // Wait long enough for the timing model to settle the
            // combinational CRC generator/checker for the original data.
            #10;

            $display("Generated CRC : %h", crc_generated);
            $display("Calculated CRC: %h", crc_no_error);

            if (crc_error_no_error !== 1'b0)
                $fatal(1, "FAIL: CRC reports an error for uncorrupted data");

            if (crc_no_error !== crc_generated)
                $fatal(1, "FAIL: CRC checker does not match generated CRC");

            $display("PASS: CRC correctly accepts uncorrupted data");
        end
    endtask

    // ------------------------------------------------------------
    // MAIN TEST SEQUENCE
    // ------------------------------------------------------------

    initial begin
        clk = 1'b0;
        rst_n = 1'b0;
        enable_one = 1'b0;
        enable_random = 1'b0;
        data_in = 16'hA5C3;

        $display("");
        $display("");
        $display("**********************************************");
        $display("* ERROR INJECTION + PARITY + CRC TESTBENCH *");
        $display("**********************************************");
        $display("Test Data = %h", data_in);

        test_reset();
        test_no_error_crc();
        test_one_bit_error();
        test_random_error();

        $display("");
        $display("**********************************************");
        $display("*           ALL TESTS PASSED                *");
        $display("**********************************************");

        #10;
        $finish;
    end

endmodule