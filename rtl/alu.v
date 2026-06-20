// =========================================================
// Module: low_power_alu
// Description: 8-bit ALU with operand isolation for low power
// =========================================================
module low_power_alu #(
    parameter WIDTH = 8
)(
    input  wire [WIDTH-1:0] A,
    input  wire [WIDTH-1:0] B,
    input  wire [3:0]       opcode,
    input  wire             enable,      // Low-power control signal
    output reg  [WIDTH-1:0] result,
    output wire             zero_flag,
    output reg              carry_flag,
    output reg              overflow_flag,
    output wire             negative_flag
);

    // -----------------------------------------------------
    // Operand Isolation (Low-Power Technique)
    // When enable = 0, operands are frozen to 0 instead of
    // letting them toggle into the combinational logic.
    // This prevents unnecessary switching activity.
    // -----------------------------------------------------
    wire [WIDTH-1:0] A_isolated;
    wire [WIDTH-1:0] B_isolated;

    assign A_isolated = enable ? A : {WIDTH{1'b0}};
    assign B_isolated = enable ? B : {WIDTH{1'b0}};

    // Internal wide result for carry detection
    reg [WIDTH:0] temp_result;

    // -----------------------------------------------------
    // Opcode definitions
    // -----------------------------------------------------
    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam AND_OP = 4'b0010;
    localparam OR_OP  = 4'b0011;
    localparam XOR_OP = 4'b0100;
    localparam NOT_A  = 4'b0101;
    localparam SHL    = 4'b0110;
    localparam SHR    = 4'b0111;
    localparam INC_A  = 4'b1000;
    localparam DEC_A  = 4'b1001;
    localparam CMP    = 4'b1010;

    always @(*) begin
        // Default values
        temp_result   = {(WIDTH+1){1'b0}};
        result        = {WIDTH{1'b0}};
        carry_flag    = 1'b0;
        overflow_flag = 1'b0;

        if (!enable) begin
            // ALU is disabled -> hold output at 0, no computation
            result        = {WIDTH{1'b0}};
            carry_flag    = 1'b0;
            overflow_flag = 1'b0;
        end else begin
            case (opcode)
                ADD: begin
                    temp_result = {1'b0, A_isolated} + {1'b0, B_isolated};
                    result      = temp_result[WIDTH-1:0];
                    carry_flag  = temp_result[WIDTH];
                    overflow_flag = (A_isolated[WIDTH-1] == B_isolated[WIDTH-1]) &&
                                     (result[WIDTH-1] != A_isolated[WIDTH-1]);
                end

                SUB: begin
                    temp_result = {1'b0, A_isolated} - {1'b0, B_isolated};
                    result      = temp_result[WIDTH-1:0];
                    carry_flag  = temp_result[WIDTH]; // borrow
                    overflow_flag = (A_isolated[WIDTH-1] != B_isolated[WIDTH-1]) &&
                                     (result[WIDTH-1] != A_isolated[WIDTH-1]);
                end

                AND_OP: result = A_isolated & B_isolated;
                OR_OP:  result = A_isolated | B_isolated;
                XOR_OP: result = A_isolated ^ B_isolated;
                NOT_A:  result = ~A_isolated;

                SHL: begin
                    result     = A_isolated << 1;
                    carry_flag = A_isolated[WIDTH-1]; // bit shifted out
                end

                SHR: begin
                    result     = A_isolated >> 1;
                    carry_flag = A_isolated[0]; // bit shifted out
                end

                INC_A: begin
                    temp_result = {1'b0, A_isolated} + 1'b1;
                    result      = temp_result[WIDTH-1:0];
                    carry_flag  = temp_result[WIDTH];
                end

                DEC_A: begin
                    temp_result = {1'b0, A_isolated} - 1'b1;
                    result      = temp_result[WIDTH-1:0];
                    carry_flag  = temp_result[WIDTH];
                end

                CMP: begin
                    // Compute A-B only to generate flags; result discarded
                    temp_result = {1'b0, A_isolated} - {1'b0, B_isolated};
                    result      = {WIDTH{1'b0}}; // CMP does not output a value
                    carry_flag  = temp_result[WIDTH];
                    overflow_flag = (A_isolated[WIDTH-1] != B_isolated[WIDTH-1]) &&
                                     (temp_result[WIDTH-1] != A_isolated[WIDTH-1]);
                end

                default: begin
                    result        = {WIDTH{1'b0}};
                    carry_flag    = 1'b0;
                    overflow_flag = 1'b0;
                end
            endcase
        end
    end

    assign zero_flag     = (result == {WIDTH{1'b0}});
    assign negative_flag = result[WIDTH-1];

endmodule