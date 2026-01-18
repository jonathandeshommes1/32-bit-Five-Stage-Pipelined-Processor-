// ============================================================================
// Control Unit
// ----------------------------------------------------------------------------
// This module decodes the instruction opcode and generates the control signals
// required to coordinate the datapath, functional units, and multiplexers
// within the processor.
//
// The control unit examines the opcode field of the instruction and produces
// the appropriate control signals for:
//   • Register file access
//   • ALU operation selection
//   • Memory read/write operations
//   • Branch and jump control
//
// Control signals are generated during the Instruction Decode (ID) stage and
// are propagated through the pipeline registers to control subsequent stages.
//
// Instruction Types Supported:
//   • R-type (register-register ALU operations)
//   • Immediate-type ALU operations
//   • Load and store instructions
//   • Conditional branches (CBZ)
//   • Unconditional branches (B)
//
// The opcode is divided as follows:
//   • opcode[5:3] : instruction class
//   • opcode[2:0] : ALU operation (passed to ALU control)
//
// The ctrl_line output bundles the main control signals together with the
// ALU operation field for convenient pipeline register storage.
// ============================================================================

module control_unit (
    input  wire [5:0]  opcode,
    output wire        Reg2Loc,
    output wire        Uncbranch,
    output wire        Branch,
    output wire        MemRead,
    output wire        Memwrite,
    output wire        memtoReg,
    output wire        ALUSrc,
    output wire        RegWrite,
    output wire [2:0]  ALUOp,
    output wire [10:0] ctrl_line
);
    // --------------------------------------------------------------------
    // Internal control buffer holding decoded control signals
    // --------------------------------------------------------------------
    reg [7:0] contr_buffer;

    // --------------------------------------------------------------------
    // Opcode decoding logic
    // --------------------------------------------------------------------
    always @(*) begin
        case (opcode[5:3])

            // R-type instruction (register-register ALU)
            3'b001: contr_buffer = 8'h01;

            // Immediate-type ALU instruction
            3'b010: contr_buffer = 8'h03;

            // Store instruction
            3'b011: contr_buffer = 8'h8A;

            // Load instruction
            3'b100: contr_buffer = 8'h97;

            // Conditional branch (CBZ)
            3'b101: contr_buffer = 8'h20;

            // Unconditional branch (B)
            3'b110: contr_buffer = 8'h40;

            // Undefined / unsupported opcode
            default: contr_buffer = 8'h00;

        endcase
    end

    // --------------------------------------------------------------------
    // Control signal assignments
    // --------------------------------------------------------------------
    assign Reg2Loc   = contr_buffer[7];
    assign Uncbranch = contr_buffer[6];
    assign Branch    = contr_buffer[5];
    assign MemRead   = contr_buffer[4];
    assign Memwrite  = contr_buffer[3];
    assign memtoReg  = contr_buffer[2];
    assign ALUSrc    = contr_buffer[1];
    assign RegWrite  = contr_buffer[0];

    // ALU operation is passed directly from opcode
    assign ALUOp = opcode[2:0];

    // Bundle control signals and ALUOp for pipeline register storage
    assign ctrl_line = {contr_buffer, opcode[2:0]};

endmodule
