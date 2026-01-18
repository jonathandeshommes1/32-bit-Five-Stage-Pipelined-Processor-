// -- ============================================================================
// -- 4-to-1 Multiplexer (32-bit)
// -- ----------------------------------------------------------------------------
// -- This module implements a 4-to-1 multiplexer using a hierarchical,
// -- structural approach composed of three 2-to-1 multiplexers.
// --
// -- A two-bit select signal is used:
// --   sel[0] selects between (x1/x2) and (x3/x4) in the first stage.
// --   sel[1] selects between the two intermediate results in the second stage.
// --
// -- This structure uses (2^sbits - 1) = 3 mux2x1 blocks for 2 selector bits.
// -- ============================================================================

module mx4x1 (
    input  [1:0]  sel,
    input  [31:0] x1,
    input  [31:0] x2,
    input  [31:0] x3,
    input  [31:0] x4,
    output [31:0] y
);

    // -- ------------------------------------------------------------------------
    // -- Internal signals for first-stage mux outputs
    // -- ------------------------------------------------------------------------
    wire [31:0] mux_buffer0;
    wire [31:0] mux_buffer1;

    // -- ------------------------------------------------------------------------
    // -- First layer: two 2-to-1 multiplexers controlled by sel[0]
    // -- ------------------------------------------------------------------------
    mux2x1 mux2x1_inst1 (
        .sel (sel[0]),
        .x1   (x1),
        .x2   (x2),
        .y   (mux_buffer0)
    );

    mux2x1 mux2x1_inst2 (
        .sel (sel[0]),
        .x1   (x3),
        .x2   (x4),
        .y   (mux_buffer1)
    );

    // -- ------------------------------------------------------------------------
    // -- Second layer: final 2-to-1 multiplexer controlled by sel[1]
    // -- ------------------------------------------------------------------------
    mux2x1 mux2x1_inst3 (
        .sel (sel[1]),
        .x1   (mux_buffer0),
        .x2   (mux_buffer1),
        .y   (y)
    );
endmodule