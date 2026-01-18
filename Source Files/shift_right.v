// ============================================================================
// 5-bit logical right shifter using a hierarchical modular approach.
// ----------------------------------------------------------------------------
// Implements a 5-stage barrel shifter capable of shifting up to 31 bits in one
// combinational path.
//
// Each stage performs a fixed right shift by 1, 2, 4, 8, or 16 bits.
// Stages are built hierarchically by cascading smaller shift modules.
// The shift amount is selected using the lower 5 bits of the shift amount input.
// ============================================================================
module shift_right (
    input [31:0] sha,
    input [31:0] x,
    output [31:0] y
);

    wire [31:0] stage [0:5];

    assign stage[0] = x;

    shift_right1  u1  (.sha(sha[0]), .x(stage[0]), .y(stage[1]));
    shift_right2  u2  (.sha(sha[1]), .x(stage[1]), .y(stage[2]));
    shift_right4  u4  (.sha(sha[2]), .x(stage[2]), .y(stage[3]));
    shift_right8  u8  (.sha(sha[3]), .x(stage[3]), .y(stage[4]));
    shift_right16 u16 (.sha(sha[4]), .x(stage[4]), .y(stage[5]));

    assign y = stage[5];

endmodule