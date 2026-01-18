// -- N-bit subtractor implemented using two's complement arithmetic.
// -- The subtraction operation is performed by computing the two's
// -- complement of the second operand (x2) and adding it to the first
// -- operand (x1) using an N-bit ripple-carry adder.
// -- This design reuses the generic adder module for both complement
// -- generation and final addition.

module subtr_n #(
    parameter integer N = 32
)(
    input  [N-1:0] x1,
    input  [N-1:0] x2,
    output [N-1:0] y
);

    // Internal signals
    reg  [N-1:0] x2_inv;
    reg  [N-1:0] one_slv;
    wire [N-1:0] x2_comp;
    wire cout_dummy1, cout_dummy2;
    wire cin_z;

    // Constant zero for carry-in
    assign cin_z = 1'b0;

    // Generate two's complement of x2
    always @(*) begin
        x2_inv = ~x2;
        one_slv = 32'h00000001;
    end

    // x2 two's complement: (~x2 + 1)
    adder_n #(.N(N)) x2_complement (
        .cin  (cin_z),
        .x1   (x2_inv),
        .x2   (one_slv),
        .y    (x2_comp),
        .cout (cout_dummy1)
    );

    // Final subtraction: x1 + x2_comp
    adder_n #(.N(N)) addition (
        .cin  (cin_z),
        .x1   (x1),
        .x2   (x2_comp),
        .y    (y),
        .cout (cout_dummy2)
    );

endmodule