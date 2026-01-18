// -- ============================================================================
// -- ALU Unit (Structural / Modular Implementation)
// -- ----------------------------------------------------------------------------
// -- The ALU is implemented using a modular and structural approach.
// -- Each arithmetic/logical operation (add, subtract, shift, AND, OR, etc.)
// -- is implemented as a separate component and instantiated in this module.
// -- 
// -- A case statement selects the correct operation result based on the
// -- alu_op control signal.
// -- 
// -- Inputs:
// --     alu_op   : selects operation
// --     operand1 : first operand
// --     operand2 : second operand
// -- 
// -- Outputs:
// --     alu_result  : operation result
// --     zero_result : asserted when alu_result == 0 (used for branches)
// -- ============================================================================

module alu_unit (
    input  [2:0]  alu_op,
    input  [31:0] operand1,
    input  [31:0] operand2,
    output reg    zero_result,
    output reg [31:0] alu_result
);

    // Internal signals
    wire [31:0] add_result;
    wire [31:0] sub_result;
    wire [31:0] lsh_result;
    wire [31:0] rsh_result;


    assign cin_z = 1'b0;

    // Instantiate adder_n
    adder_n add_inst (
        .cin  (1'b0),
        .x1   (operand1),
        .x2   (operand2),
        .y    (add_result),
        .cout ()
    );

    // Instantiate subtr_n
    subtr_n sub_inst (
        .x1 (operand1),
        .x2 (operand2),
        .y  (sub_result)
    );

    // Instantiate shift_left
    shift_left lsh_inst (
        .sha (operand2),
        .x   (operand1),
        .y   (lsh_result)
    );

    // Instantiate shift_right
    shift_right rsh_inst (
        .sha (operand2),
        .x   (operand1),
        .y   (rsh_result)
    );

    // ALU logic
    always @(*) begin
        alu_result  = 32'b0;
        zero_result = 1'b0;

        case (alu_op)
            3'b001: alu_result = add_result;
            3'b010: alu_result = sub_result;
            3'b011: alu_result = operand1 & operand2;
            3'b100: alu_result = operand1 | operand2;
            3'b101: alu_result = lsh_result;
            3'b110: alu_result = rsh_result;
            3'b111: begin
                if ((operand1 ^ 32'b0) == 32'b0)
                    zero_result = 1'b1;
                else
                    zero_result = 1'b0;
            end
            default: alu_result = 32'b0;
        endcase
    end

endmodule