// ============================================================================
// MEM/WB Pipeline Register (Buffer)
// ----------------------------------------------------------------------------
// This module stores the outputs of the Memory (MEM) stage and forwards them
// to the Write-Back (WB) stage on each rising clock edge.
// 
// Pipeline registers hold both:
//   • Data signals (memory read data, ALU result, destination register)
//   • Control signals (which determine what is written back to the register file)
// 
// The MEM/WB buffer splits control signals into:
//   • MemToReg : selects data source for write-back (memory or ALU result)
//   • RegWrite : enables writing back to the register file
// 
// Control bit mapping for WB input (EX_MEM_WB[1 downto 0]) is:
//   EX_MEM_WB(1) = MemToReg
//   EX_MEM_WB(0) = RegWrite
// 
// The buffer updates on the rising clock edge and supports reset.
// ============================================================================

module MEM_WB_BUFFER (
    input  wire        clk,
    input  wire        rs,
    input  wire [1:0]  EX_MEM_WB,

    input  wire [31:0] data_read,
    input  wire [31:0] EX_MEM_alur,
    input  wire [4:0]  EX_MEM_Rd,

    output reg  [31:0] MEM_WB_memd,
    output reg  [31:0] MEM_WB_alur,
    output reg  [4:0]  MEM_WB_Rd,

    // control signals for WB stage
    output reg         MemToReg,
    output reg         RegWrite
);

    always @(posedge clk or posedge rs) begin
        if (rs == 1'b1) begin
            MEM_WB_memd  <= 32'b0;
            MEM_WB_alur  <= 32'b0;
            MEM_WB_Rd    <= 5'b0;

            // control signals
            MemToReg <= 1'b0;
            RegWrite <= 1'b0;

        end else begin
            MEM_WB_memd  <= data_read;
            MEM_WB_alur  <= EX_MEM_alur;
            MEM_WB_Rd    <= EX_MEM_Rd;

            // control signals
            MemToReg <= EX_MEM_WB[1];
            RegWrite <= EX_MEM_WB[0];
        end
    end

endmodule