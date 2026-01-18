module full_adder (
    input  cin,
    input  x1,
    input  x2,
    output y,
    output cout
);

    assign y    = x1 ^ x2 ^ cin;
    assign cout = (x1 & x2) | (cin & (x1 ^ x2));

endmodule