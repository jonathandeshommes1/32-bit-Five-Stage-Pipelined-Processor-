// ============================================================================
// EX/MEM Pipeline Register (Buffer)
// ----------------------------------------------------------------------------
// This module stores the outputs of the Execute (EX) stage and forwards them
// to the Memory (MEM) stage on each rising clock edge.
// 
// Pipeline registers hold both:
//   • Data signals (ALU result, branch address, register data)
//   • Control signals (which control how functional units operate)
// 
// The EX/MEM buffer splits control signals into:
//   • MEM stage controls: {Uncbranch, Branch, MemRead, MemWrite}
//   • WB stage controls : {MemToReg, RegWrite}  (passed through EX_MEM_WB)
// 
// Control bit mapping for MEM input (MEM[3 downto 0]) is:
//   MEM(3) = Uncbranch
//   MEM(2) = Branch
//   MEM(1) = MemRead
//   MEM(0) = MemWrite
// 
// The buffer updates on the rising clock edge and supports reset.
// ============================================================================

module EX_MEM_BUFFER (
    input  wire        clk,
    input  wire        rs,
    input  wire [3:0]  MEM,
    input  wire [1:0]  WB,
    input  wire [31:0] branch_addr,
    input  wire        zero_result,
    input  wire [31:0] alu_result,
    input  wire [31:0] ID_EX_reg2_d,
    input  wire [4:0]  ID_EX_Rd,

    output reg  [1:0]  EX_MEM_WB,
    output reg  [31:0] EX_MEM_baddr,
    output reg         EX_MEM_zero,
    output reg  [31:0] EX_MEM_alur,
    output reg  [31:0] write_data,
    output reg  [4:0]  EX_MEM_Rd,

    // control signals for MEM stage
    output reg         Uncbranch,
    output reg         Branch,
    output reg         MemRead,
    output reg         MemWrite
);

    always @(posedge clk or posedge rs) begin
        if (rs == 1'b1) begin
            EX_MEM_WB    <= 2'b00;
            EX_MEM_zero  <= 1'b0;
            EX_MEM_alur  <= 32'b0;
            write_data   <= 32'b0;
            EX_MEM_baddr <= 32'b0;
            EX_MEM_Rd    <= 5'b0;

            Uncbranch  <= 1'b0;
            Branch     <= 1'b0;
            MemRead    <= 1'b0;
            MemWrite   <= 1'b0;

        end else begin
            EX_MEM_WB    <= WB;
            EX_MEM_zero  <= zero_result;
            EX_MEM_alur  <= alu_result;
            write_data   <= ID_EX_reg2_d;
            EX_MEM_baddr <= branch_addr;
            EX_MEM_Rd    <= ID_EX_Rd;

            // control signals for MEM stage
            Uncbranch  <= MEM[3];
            Branch     <= MEM[2];
            MemRead    <= MEM[1];
            MemWrite   <= MEM[0];
        end
    end

endmodule