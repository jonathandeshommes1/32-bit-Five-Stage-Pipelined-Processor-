module shift_right1 (
    input sha,
    input [31:0] x,
    output reg [31:0] y
);

    integer i;
    always @(*) begin
        if (sha) begin
            for (i = 0; i < 31; i = i + 1)
                y[i] = x[i+1];
            y[31] = 1'b0;
        end else begin
            y = x;
        end
    end

endmodule