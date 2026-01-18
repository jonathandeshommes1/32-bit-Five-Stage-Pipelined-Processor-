// -- ============================================================================
// -- IF/ID Pipeline Register (Buffer)
// -- ----------------------------------------------------------------------------
// -- This module stores the outputs of the Instruction Fetch (IF) stage and
// -- forwards them to the Instruction Decode (ID) stage on each rising clock edge.
// --
// -- The buffer captures:
// --   • Program Counter (PC) address
// --   • Fetched instruction
// --   • Branch prediction taken flag
// --
// -- The register supports:
// --   • Reset (rs) - clears outputs
// --   • Enable (en) - allows pipeline stall by holding current values
// --   • Flush (Flush) - clears pipeline stage when a branch is mispredicted
// --
// -- This ensures correct instruction flow through the pipeline and supports
// -- hazard control and branch recovery.
// -- ============================================================================

module IF_ID_BUFFER (
    input  wire         clk,
    input  wire         rs,
    input  wire         en,
    input  wire         Taken,
    input  wire         Flush,
    input  wire [31:0]  pc_out,
    input  wire [31:0]  instruction,

    output reg          IF_ID_Taken,
    output reg [31:0]   IF_ID_pc_addr,
    output reg [31:0]   IF_ID_instr
);

    always @(posedge clk or posedge rs) begin
        if (rs) begin
            IF_ID_pc_addr <= 32'b0;
            IF_ID_instr   <= 32'b0;
            IF_ID_Taken   <= 1'b0;
        end else begin
            if (Flush && (en != 1'b0)) begin
                IF_ID_pc_addr <= 32'b0;
                IF_ID_instr   <= 32'b0;
                IF_ID_Taken   <= 1'b0;
            end else if (en) begin
                IF_ID_pc_addr <= pc_out;
                IF_ID_instr   <= instruction;
                IF_ID_Taken   <= Taken;
            end
        end
    end

endmodule