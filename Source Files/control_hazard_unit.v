// -- ============================================================================
// -- Control Hazard Unit with Early Branch Resolution
// -- ----------------------------------------------------------------------------
// -- Control hazards occur when branches or jumps change the normal sequential
// -- flow of instruction execution.
// --
// -- Branch outcome is normally resolved in the Execute (EX) stage, creating a
// -- delay between instruction fetch and knowing the correct next PC. During this
// -- delay, incorrect instructions may be fetched into the pipeline.
// --
// -- To sustain pipeline throughput (one instruction fetched per cycle), the
// -- processor must predict the next PC before the branch outcome is known.
// --
// -- This unit supports dynamic branch prediction and early branch resolution by:
// --   • Comparing branch operands as early as possible
// --   • Forwarding updated register values when needed
// --   • Detecting mispredictions
// --   • Flushing incorrectly fetched instructions
// --
// -- Branch Prediction Concepts:
// --   • Static prediction assumes branches are always taken or not taken
// --   • Dynamic prediction uses runtime behavior (e.g., 2-bit predictor)
// --   • Loops benefit greatly from dynamic prediction (mispredict only first
// --     and last iterations)
// --
// -- Early Branch Resolution:
// --   • Normally branches are resolved in EX, causing a 2-cycle penalty
// --   • Resolving the branch earlier reduces the penalty to 1 cycle
// --   • Faster resolution allows mispredicted instructions to be flushed sooner
// --
// -- Forwarding Support:
// --   • Branch comparisons may depend on registers recently written by earlier
// --     instructions
// --   • Forwarding (bypassing) is required to supply the most recent value
// --   • Prevents incorrect branch decisions due to stale register data
// --
// -- Pipeline Control:
// --   • IF.Flush is asserted when a prediction is wrong
// --   • Flushing inserts a NOP (instruction with no side effects)
// --   • PC-relative branches compute target as PC + immediate offset
// --
// -- This design improves CPI by reducing control hazard penalties while
// -- maintaining correctness.
// -- ============================================================================

module control_hazard_unit (
    input  wire        Branch,
    input  wire        IF_ID_Taken,
    input  wire [31:0] reg1_data,
    input  wire [4:0]  reg1_addr,

    // ID/EX pipeline signals
    input  wire [4:0]  ID_EX_Rd,
    input  wire        idex_RegWrite,
    input  wire [31:0] alu_result,

    // EX/MEM pipeline signals
    input  wire [4:0]  EX_MEM_Rd,
    input  wire        exmem_RegWrite,
    input  wire [31:0] EX_MEM_alur,

    // MEM/WB pipeline signals
    input  wire [4:0]  MEM_WB_Rd,
    input  wire        memwb_RegWrite,
    input  wire [31:0] MEM_WB_alur,

    // Pipeline control output
    output reg         IF_Flush
);

    // -- ------------------------------------------------------------------------
    // -- Internal signals for forwarding
    // -- ------------------------------------------------------------------------
    reg  Rdata_sel;
    reg  [31:0] forward_data;
    wire [31:0] data_out;
    wire zero_check;

    // -- ------------------------------------------------------------------------
    // -- Forwarding logic for branch operand comparison
    // -- Ensures the most recent register value is used
    // -- ------------------------------------------------------------------------
    always @(*) begin
        Rdata_sel   = 1'b0;
        forward_data = 32'b0;

        if (Branch) begin
            if ((ID_EX_Rd == reg1_addr) && idex_RegWrite) begin
                Rdata_sel   = 1'b1;
                forward_data = alu_result;
            end
            else if ((EX_MEM_Rd == reg1_addr) && exmem_RegWrite) begin
                Rdata_sel   = 1'b1;
                forward_data = EX_MEM_alur;
            end
            else if ((MEM_WB_Rd == reg1_addr) && memwb_RegWrite) begin
                Rdata_sel   = 1'b1;
                forward_data = MEM_WB_alur;
            end
        end
    end

    // -- ------------------------------------------------------------------------
    // -- Mux selects either register file data or forwarded data
    // -- ------------------------------------------------------------------------
    assign data_out = (Rdata_sel) ? forward_data : reg1_data;

    // -- ------------------------------------------------------------------------
    // -- Zero comparison for branch condition evaluation
    // -- ------------------------------------------------------------------------
    assign zero_check = (data_out == 32'h00000000) ? 1'b1 : 1'b0;

    // -- ------------------------------------------------------------------------
    // -- Misprediction detection and pipeline flush control
    // -- ------------------------------------------------------------------------
    always @(*) begin
        if (Branch) begin
            if (zero_check == IF_ID_Taken)
                IF_Flush = 1'b0;    // correct prediction
            else
                IF_Flush = 1'b1;    // misprediction: flush IF stage
        end else begin
            IF_Flush = 1'b0;
        end
    end

endmodule