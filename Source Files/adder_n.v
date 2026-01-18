// -- ============================================================================
// -- N-bit Ripple-Carry Adder (32-bit by default)
// -- ----------------------------------------------------------------------------
// -- This module implements an N-bit ripple-carry adder using a structural
// -- approach. It instantiates N copies of a 1-bit full adder and cascades them
// -- to form the multi-bit adder.
// --
// -- Carry-out from each full adder stage is passed to the next stage through an
// -- internal carry chain signal.
// --
// -- Generic:
// --   N : number of bits (default = 32)
// -- ============================================================================

module adder_n #(
    parameter integer N = 32
)(
    input  cin,
    input  [N-1:0] x1,
    input  [N-1:0] x2,
    output [N-1:0] y,
    output cout
);

    // Internal carry chain
    wire [N:0] carry;

    // Initial carry-in
    assign carry[0] = cin;

    // Generate N full adders
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : gen_adders
            full_adder adder_N_bit (
                .cin  (carry[i]),
                .x1   (x1[i]),
                .x2   (x2[i]),
                .y    (y[i]),
                .cout (carry[i+1])
            );
        end
    endgenerate

    // Final carry-out
    assign cout = carry[N];

endmodule