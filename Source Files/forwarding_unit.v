// -- ============================================================================
// -- Forwarding Unit (Data Hazard Resolution)
// -- ----------------------------------------------------------------------------
// -- This module implements a forwarding (bypassing) unit that operates in the
// -- Execute (EX) pipeline stage of a pipelined processor.
// --
// -- The purpose of forwarding is to resolve data hazards that occur when an
// -- instruction in the EX or MEM write stage thant requires a register value 
// -- that has not yet been written back to the register file by a previous instruction.
// --
// -- Instead of stalling the pipeline and waiting for the Write-Back (WB) stage,
// -- the required data is forwarded directly from pipeline registers (EX/MEM or
// -- MEM/WB) to the ALU input operands.
// --
// -- Forwarding prevents the instruction from reading stale values from the
// -- register file and improves overall pipeline performance.
// --
// -- Load-use hazards (e.g., LDUR followed immediately by a dependent instruction)
// -- cannot be fully resolved by forwarding and require a stall, which is handled
// -- by the hazard detection unit.
// --
// -- Forwarding Conditions:
// --   1a. EX/MEM.RegisterRd = ID/EX.RegisterRn
// --   1b. EX/MEM.RegisterRd = ID/EX.RegisterRm
// --   2a. MEM/WB.RegisterRd = ID/EX.RegisterRn
// --   2b. MEM/WB.RegisterRd = ID/EX.RegisterRm
// --
// -- Priority is given to EX/MEM forwarding over MEM/WB forwarding to ensure the
// -- most recent value is used.
// --
// -- Register 31 is excluded as it represents the zero register.
// --
// -- Forwarding Control Encoding:
// --   00 -> Register file value
// --   01 -> ALU result from EX/MEM stage
// --   10 -> ALU result / load data from MEM/WB stage
// --   11 -> Immediate value
// -- ============================================================================

module forwarding_unit (
    input  wire        ALUSrc,           // R-type or immediate
    input  wire [4:0]  ID_EX_Rn,
    input  wire [4:0]  ID_EX_Rm,
    input  wire [4:0]  ID_EX_Rd,

    // -- EX/MEM pipeline signals
    input  wire        EX_MEM_RegWrite,
    input  wire        ID_EX_MemRead,
    input  wire        EX_MEM_MemWrite,
    input  wire [4:0]  EX_MEM_Rd,

    // -- MEM/WB pipeline signals
    input  wire        MEM_WB_RegWrite,
    input  wire [4:0]  MEM_WB_Rd,

    // -- Debug / hazard detection outputs
    output reg  [31:0] dHazard1_detect,
    output reg  [31:0] dHazard2_detect,
    output reg  [31:0] dHazard3_detect,
    output reg  [31:0] dHazard4_detect,
    output reg  [31:0] dHazard5_detect,

    // -- Forwarding control outputs -> control muxes
    output reg  [1:0]  ForwardA,
    output reg  [1:0]  ForwardB,
    output reg  [1:0]  ForwardC
);

    // -- ------------------------------------------------------------------------
    // -- Forwarding decision logic
    // -- ------------------------------------------------------------------------
    always @(*) begin

        // -- ----------------------------------------------------------------
        // -- Source Operand A (Rn) Forwarding
        // -- ----------------------------------------------------------------
        if ((EX_MEM_RegWrite == 1'b1) &&
            (ID_EX_Rn == EX_MEM_Rd) &&
            (EX_MEM_MemWrite == 1'b0)) begin

            ForwardA <= 2'b01;     // Forward from EX/MEM
            dHazard1_detect <= 1;

        end else if ((MEM_WB_RegWrite == 1'b1) &&
                     (ID_EX_Rn == MEM_WB_Rd) &&
                     ((MEM_WB_Rd != EX_MEM_Rd) || (EX_MEM_MemWrite == 1'b1))) begin

            ForwardA <= 2'b10;     // Forward from MEM/WB
            dHazard1_detect <= 2;

        end else begin
            ForwardA <= 2'b00;     // No hazard
            dHazard1_detect <= 0;
        end


        // -- ----------------------------------------------------------------
        // -- Source Operand B (Rm / Immediate) Forwarding
        // -- ----------------------------------------------------------------
        if (ALUSrc == 1'b1) begin
            ForwardB <= 2'b11;     // Immediate operand
            dHazard2_detect <= 3;

        end else if ((EX_MEM_RegWrite == 1'b1) &&
                     (ID_EX_Rm == EX_MEM_Rd) &&
                     (EX_MEM_MemWrite == 1'b0)) begin

            ForwardB <= 2'b01;     // Forward from EX/MEM
            dHazard2_detect <= 1;

        end else if ((MEM_WB_RegWrite == 1'b1) &&
                     (ID_EX_Rm == MEM_WB_Rd) &&
                     ((MEM_WB_Rd != EX_MEM_Rd) || (EX_MEM_MemWrite == 1'b1))) begin

            ForwardB <= 2'b10;     // Forward from MEM/WB
            dHazard2_detect <= 2;

        end else begin
            ForwardB <= 2'b00;     // No hazard
            dHazard2_detect <= 0;
        end


        // -- ----------------------------------------------------------------
        // -- Store Data Forwarding (STUR)
        // -- ----------------------------------------------------------------
        // -- Ensures correct data is written to memory when a store depends
        // -- on a value still in the pipeline.
        // -- ----------------------------------------------------------------
        if ((ID_EX_MemRead == 1'b1) && (ID_EX_Rd == EX_MEM_Rd)) begin
            ForwardC <= 2'b01;     // Forward from EX/MEM
            dHazard3_detect <= 1;

        end else if ((ID_EX_MemRead == 1'b1) &&
                     (ID_EX_Rd == MEM_WB_Rd) &&
                     (MEM_WB_Rd != EX_MEM_Rd)) begin

            ForwardC <= 2'b10;     // Forward from MEM/WB
            dHazard3_detect <= 2;

        end else begin
            ForwardC <= 2'b00;     // No hazard
            dHazard3_detect <= 0;
        end

    end

endmodule