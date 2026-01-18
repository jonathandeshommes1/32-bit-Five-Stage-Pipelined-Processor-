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
module shift_left (
    input [31:0] sha,
    input [31:0] x,
    output [31:0] y
);

    wire [31:0] stage [0:5];
    wire [4:0] shift;

    assign stage[0] = x;
    assign shift = sha[4:0];

    shift_left1  left1_inst  (.sha(shift[0]), .x(stage[0]), .y(stage[1]));
    shift_left2  left2_inst  (.sha(shift[1]), .x(stage[1]), .y(stage[2]));
    shift_left4  left4_inst  (.sha(shift[2]), .x(stage[2]), .y(stage[3]));
    shift_left8  left8_inst  (.sha(shift[3]), .x(stage[3]), .y(stage[4]));
    shift_left16 left16_inst (.sha(shift[4]), .x(stage[4]), .y(stage[5]));

    assign y = stage[5];

endmodule