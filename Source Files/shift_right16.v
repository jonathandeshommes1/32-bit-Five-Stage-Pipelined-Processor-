module shift_right16 (
    input sha,
    input [31:0] x,
    output [31:0] y
);

    parameter N = 2;
    wire [31:0] stage [0:N];

    assign stage[0] = x;

    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : rshift16_gen
            shift_right8 rshift8_inst (
                .sha(sha),
                .x(stage[i]),
                .y(stage[i+1])
            );
        end
    endgenerate

    assign y = stage[N];

endmodule