module shift_left1 (
    input sha,
    input [31:0] x,
    output reg [31:0] y
);

    integer i;
    always @(*) begin
        if (sha) begin
            for (i = 31; i > 0; i = i - 1)
                y[i] = x[i-1];
            y[0] = 1'b0;
        end else begin
            y = x;
        end
    end

endmodule