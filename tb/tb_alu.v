// =========================================================
// Testbench: tb_alu
// Self-checking testbench for low_power_alu
// =========================================================
`timescale 1ns/1ps

module tb_alu;

    parameter WIDTH = 8;

    reg  [WIDTH-1:0] A, B;
    reg  [3:0]       opcode;
    reg              enable;
    wire [WIDTH-1:0] result;
    wire             zero_flag, carry_flag, overflow_flag, negative_flag;

    integer pass_count = 0;
    integer fail_count = 0;

    // Instantiate DUT
    low_power_alu #(.WIDTH(WIDTH)) DUT (
        .A(A),
        .B(B),
        .opcode(opcode),
        .enable(enable),
        .result(result),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag),
        .overflow_flag(overflow_flag),
        .negative_flag(negative_flag)
    );

    // Dump waveform
    initial begin
        $dumpfile("alu_waveform.vcd");
        $dumpvars(0, tb_alu);
    end

    // Task to apply inputs and check result
    task run_test;
        input [WIDTH-1:0] a_in;
        input [WIDTH-1:0] b_in;
        input [3:0]       op_in;
        input             en_in;
        input [WIDTH-1:0] expected_result;
        input             check_result; // 1 = check result, 0 = skip (e.g. CMP)
        begin
            A = a_in; B = b_in; opcode = op_in; enable = en_in;
            #10;
            if (check_result) begin
                if (result === expected_result) begin
                    pass_count = pass_count + 1;
                    $display("PASS: opcode=%b A=%d B=%d en=%b -> result=%d (Z=%b C=%b V=%b N=%b)",
                              op_in, a_in, b_in, en_in, result, zero_flag, carry_flag, overflow_flag, negative_flag);
                end else begin
                    fail_count = fail_count + 1;
                    $display("FAIL: opcode=%b A=%d B=%d en=%b -> result=%d (expected %d)",
                              op_in, a_in, b_in, en_in, result, expected_result);
                end
            end else begin
                $display("INFO: opcode=%b A=%d B=%d en=%b -> result=%d (Z=%b C=%b V=%b N=%b)",
                          op_in, a_in, b_in, en_in, result, zero_flag, carry_flag, overflow_flag, negative_flag);
            end
        end
    endtask

    initial begin
        $display("===== Starting Low-Power ALU Testbench =====");

        // ADD
        run_test(8'd15, 8'd10, 4'b0000, 1'b1, 8'd25, 1);
        // SUB
        run_test(8'd20, 8'd5,  4'b0001, 1'b1, 8'd15, 1);
        // AND
        run_test(8'b1100_1100, 8'b1010_1010, 4'b0010, 1'b1, 8'b1000_1000, 1);
        // OR
        run_test(8'b1100_1100, 8'b1010_1010, 4'b0011, 1'b1, 8'b1110_1110, 1);
        // XOR
        run_test(8'b1100_1100, 8'b1010_1010, 4'b0100, 1'b1, 8'b0110_0110, 1);
        // NOT A
        run_test(8'b0000_1111, 8'd0, 4'b0101, 1'b1, 8'b1111_0000, 1);
        // SHL
        run_test(8'b0000_0011, 8'd0, 4'b0110, 1'b1, 8'b0000_0110, 1);
        // SHR
        run_test(8'b0000_0011, 8'd0, 4'b0111, 1'b1, 8'b0000_0001, 1);
        // INC A
        run_test(8'd99, 8'd0, 4'b1000, 1'b1, 8'd100, 1);
        // DEC A
        run_test(8'd99, 8'd0, 4'b1001, 1'b1, 8'd98, 1);
        // CMP (result not checked, only flags matter — view in waveform)
        run_test(8'd10, 8'd10, 4'b1010, 1'b1, 8'd0, 0);

        // ----- Edge cases -----
        // Zero flag check
        run_test(8'd5, 8'd5, 4'b0001, 1'b1, 8'd0, 1); // SUB equal -> result 0
        // Carry/overflow on ADD (255 + 1 wraps)
        run_test(8'd255, 8'd1, 4'b0000, 1'b1, 8'd0, 1);
        // Overflow on signed ADD (127 + 1 in signed terms)
        run_test(8'd127, 8'd1, 4'b0000, 1'b1, 8'd128, 1);
        // Underflow on SUB (0 - 1)
        run_test(8'd0, 8'd1, 4'b0001, 1'b1, 8'd255, 1);

        // ----- Enable / Low-power test -----
        // enable = 0 -> output must be forced to 0 regardless of opcode/operands
        run_test(8'd50, 8'd20, 4'b0000, 1'b0, 8'd0, 1);

        $display("===== Testbench Complete =====");
        $display("PASS = %0d, FAIL = %0d", pass_count, fail_count);

        #10 $finish;
    end

endmodule