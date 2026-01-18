// - 2x1mux used to select between 2 inputs
// - controlled by a selector pin

module mux2x1 #(
    parameter N = 32
)(
    input              sel,
    input  [N-1:0]     x1,
    input  [N-1:0]     x2,
    output [N-1:0]     y
);

    assign y = (sel == 1'b0) ? x1 : x2;

endmodule