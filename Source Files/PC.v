// -- ============================================================================
// -- Program Counter (PC)
// -- ----------------------------------------------------------------------------
// -- The PC module stores the address of the current instruction and updates it
// -- on each rising clock edge when enabled.
// --
// -- It receives the next instruction address (pc_in) and outputs the current
// -- instruction address (pc_out) to the instruction memory.
// --
// -- When reset is asserted, the PC is cleared to zero.
// -- The PC can also be stalled (enable deasserted) to handle load-use
// -- data dependencies in the pipeline.
// -- ============================================================================ 

module PC (
    input  wire        clk,
    input  wire        reset,
    input  wire        en,
    input  wire [31:0] pc_in,   // next instruction address
    output wire [31:0] pc_out   // current instruction address
);

    // -------------------------------------------------
    // Program counter register
    // -------------------------------------------------
    reg [31:0] pc_reg;

    // -------------------------------------------------
    // PC update logic
    // -------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_reg <= 32'b0;
        end else if (en) begin
            pc_reg <= pc_in;
        end
    end

    // -------------------------------------------------
    // Output assignment
    // -------------------------------------------------
    assign pc_out = pc_reg;

endmodule