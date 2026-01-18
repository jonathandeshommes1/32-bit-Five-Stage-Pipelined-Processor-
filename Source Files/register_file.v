// - register_file.v
// - 32-register file 
// - supports 2 register reads and 1 register write
// - Write on rising edge when write_en = 1
// - Read on falling edge (race condtion)(single cycle)
// - Allows WB stage to update before IF/ID reads 

module register_file (
    input         clk,
    input         reset,
    input         write_en,
    input  [4:0]  reg1_addr,
    input  [4:0]  reg2_addr,
    input  [4:0]  write_addr,
    input  [31:0] write_data,
    output reg [31:0] reg1_data,
    output reg [31:0] reg2_data
);

    // -------------------------------------------------
    // Register array: 32 x 32-bit
    // -------------------------------------------------
    reg [31:0] regs [0:31];

    integer r1_addr;
    integer r2_addr;
    integer w_addr;

    // -------------------------------------------------
    // Address decode to integer(combinational)
    // -------------------------------------------------
    always @(*) begin
        r1_addr = reg1_addr;
        r2_addr = reg2_addr;
        w_addr  = write_addr;
    end

    // -------------------------------------------------
    // SYNCHRONOUS WRITE (posedge) (reset asynchronous to clk)
    // -------------------------------------------------
    integer i;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'b0;
        end else if (write_en) begin
            regs[w_addr] <= write_data;
        end
    end

    // -------------------------------------------------
    // SYNCHRONOUS READ (negedge)
    // -------------------------------------------------
    always @(negedge clk or posedge reset) begin
        if (reset) begin
            reg1_data <= 32'b0;
            reg2_data <= 32'b0;
        end else begin
            reg1_data <= regs[r1_addr];
            reg2_data <= regs[r2_addr];
        end
    end   


endmodule