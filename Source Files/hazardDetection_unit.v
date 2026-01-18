// -- ============================================================================
// -- Hazard Detection Unit (Load-Use Hazard)
// -- ----------------------------------------------------------------------------
// -- This module implements the hazard detection logic responsible for handling
// -- load-use data hazards in a pipelined processor.
// --
// -- A load-use hazard occurs when an instruction attempts to read a register
// -- immediately after a load instruction that writes to the same register.
// -- Since the loaded data is not available until the MEM stage, forwarding
// -- alone cannot resolve this dependency.
// --
// -- To maintain correctness, the pipeline must be stalled for one cycle.
// -- This unit operates during the Instruction Decode (ID) stage and detects
// -- whether the instruction currently in ID depends on the result of a load
// -- instruction in the EX stage.
// --
// -- Stall Mechanism:
// --   • Prevents the PC from updating (pc_en = '0')
// --   • Prevents the IF/ID pipeline register from latching a new instruction
// --   • Inserts a bubble (NOP) into the pipeline -> starting at EX stage
// --
// -- The bubble is created by deasserting all control signals in the ID/EX
// -- pipeline register, ensuring no state changes occur in the EX, MEM,
// -- or WB stages during the stall cycle.
// --
// -- Reg2Loc and branch_check are used to determine whether the second source
// -- register (Rm) is actually read by the current instruction and to exclude
// -- branch instructions handled by the control hazard unit.
// --
// -- This approach ensures that dependent instructions execute with correct
// -- data while minimizing pipeline disruption.
// -- ============================================================================

module hazardDetection_unit (
    input  wire        ID_EX_MemRead,   // load instruction in EX stage
    input  wire [4:0]  IF_ID_Rn,
    input  wire [4:0]  IF_ID_Rm,
    input  wire [4:0]  ID_EX_Rd,
    input  wire        Reg2Loc,        // selects second source register
    input  wire [2:0]  branch_check,

    // Pipeline control outputs
    output reg         Stall,          // insert pipeline bubble
    output reg         pc_en,          // enable PC update
    output reg         IF_ID_wen       // enable IF/ID register write
);

    // -- ------------------------------------------------------------------------
    // -- Load-use hazard detection logic
    // -- ------------------------------------------------------------------------
    always @(*) begin
        // -- Detect dependency on a preceding load instruction
        if ((ID_EX_MemRead == 1'b1) &&
            (
                (IF_ID_Rn == ID_EX_Rd) ||
                (
                    (IF_ID_Rm == ID_EX_Rd) &&
                    (Reg2Loc != 1'b1) &&
                    (branch_check != 3'b101) &&
                    (branch_check != 3'b110)
                )
            )
        ) begin

            // -- Stall pipeline for one cycle
            Stall     = 1'b1;
            pc_en     = 1'b0;
            IF_ID_wen = 1'b0;

        end else begin
            // -- No hazard: normal pipeline operation
            Stall     = 1'b0;
            pc_en     = 1'b1;
            IF_ID_wen = 1'b1;
        end
    end

endmodule