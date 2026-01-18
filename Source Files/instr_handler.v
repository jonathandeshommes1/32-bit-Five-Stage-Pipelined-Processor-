// -- This unit decodes a 32-bit instruction and extracts the opcode,
// -- register operands, and immediate field required by the datapath.
// -- It also generates the Reg2Loc control signal used to select the
// -- second source register for specific instruction formats.

module instr_handler (
    input  wire [31:0] instr,       // 32-bit instruction input

    output wire [5:0]  opcode,        // Instruction opcode field
    output wire [31:0] imm_value,     // Zero-extended immediate value
    output wire [4:0]  reg2Loc1,      // Rm: second source register
    output wire [4:0]  reg1Loc,       // Rn: first source register
    output wire [4:0]  reg2Loc2,      // Rd or Rt destination register

    // Control signal used to select between reg2Loc1 and reg2Loc2
    output reg         Reg2Loc
);

    // Extract opcode field
    assign opcode = instr[30:25];

    // Zero-extend 5-bit immediate field to 32 bits
    assign imm_value = {27'b0, instr[24:20]};

    // Extract register fields
    assign reg1Loc  = instr[9:5];     // Source register Rn
    assign reg2Loc1 = instr[19:15];   // Source register Rm
    assign reg2Loc2 = instr[4:0];     // Destination register Rd/Rt

    // Reg2Loc selection logic
    // Used for instructions where the second operand comes from Rd/Rt
    always @(*) begin
        case (instr[30:25])
            6'b011001,
            6'b100001: Reg2Loc = 1'b1;
            default:   Reg2Loc = 1'b0;
        endcase
    end

endmodule