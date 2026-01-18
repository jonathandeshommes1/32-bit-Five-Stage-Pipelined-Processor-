// -- ============================================================================
// -- 2-Bit Branch Prediction Unit
// -- ----------------------------------------------------------------------------
// -- This module implements a 2-bit branch prediction scheme.
// -- In a 2-bit predictor, a prediction must be wrong twice before it changes,
// -- which significantly reduces misprediction for strongly biased branches.
// --
// -- A Branch Prediction Buffer (BPB) is accessed during the IF pipeline stage
// -- using the instruction address. The predictor maintains four states:
// --
// --   D : Strongly Taken
// --   C : Weakly Taken
// --   B : Weakly Not Taken
// --   A : Strongly Not Taken
// --
// -- The midpoint of the state range forms the division between taken and
// -- not-taken predictions. By using two bits instead of one, a branch that
// -- strongly favors taken or not taken will be mispredicted only once.
// --
// -- On a misprediction (pipeline flush), the FSM transitions toward the
// -- opposite direction and the untaken PC is restored to recover execution.
// -- ============================================================================

module bprediction_unit (
    input  wire         clk,
    input  wire         rst,
    input  wire [31:0]  pc_out,
    input  wire [2:0]   prev_branch,
    input  wire [2:0]   curr_branch,
    input  wire         flushed,
    input  wire [31:0]  pc_incr,
    input  wire [31:0]  branch_addr,

    output reg          Taken,
    output reg  [1:0]   PCSrc,
    output reg  [31:0]  prvinstr_addr
);

    // -- 2-bit saturating counter states
    localparam A = 2'b00; // Strongly Not Taken
    localparam B = 2'b01; // Weakly Not Taken
    localparam C = 2'b10; // Weakly Taken
    localparam D = 2'b11; // Strongly Taken

    reg [1:0] pr_state;
    reg [1:0] nx_state;

    // --
    reg        take_branch;
    wire [31:0] untaken_addr;

    // -- ------------------------------------------------------------------------
    // -- State register
    // -- ------------------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pr_state <= D;  // default: strongly taken
        end else begin
            if (prev_branch == 3'b101) begin
                pr_state <= nx_state;
            end
        end
    end

    // -- ------------------------------------------------------------------------
    // -- Next-state logic and prediction decision -> take_branch
    // -- ------------------------------------------------------------------------
    always @(*) begin
        nx_state    = pr_state;
        take_branch = 1'b1;

        if (prev_branch == 3'b101) begin
            case (pr_state)
                D: begin
                    take_branch = 1'b1;
                    if (flushed) begin
                        nx_state = C;
                    end
                end

                C: begin
                    take_branch = 1'b1;
                    if (flushed) begin
                        nx_state = B;
                    end else begin
                        nx_state = D;
                    end
                end

                B: begin
                    take_branch = 1'b0;
                    if (flushed) begin
                        nx_state = C;
                    end else begin
                        nx_state = A;
                    end
                end

                A: begin
                    take_branch = 1'b0;
                    if (flushed) begin
                        nx_state = B;
                    end
                end

                default: begin
                    nx_state = D;
                    take_branch = 1'b1;
                end
            endcase
        end
    end

    // -- ------------------------------------------------------------------------
    // -- Mux selects which address to store for recovery (branch_addr or pc_addr)
    // -- ------------------------------------------------------------------------
    mux2x1 mux7_instr (
        .sel(take_branch),
        .x1  (branch_addr),
        .x2  (pc_incr),
        .y  (untaken_addr)
    );

    // -- ------------------------------------------------------------------------
    // -- Save untaken instruction address for misprediction correction (infers FF for net)
    // -- if the instrustion is later flushed in ID/EX by control_hazard_unit
    // -- ------------------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            prvinstr_addr <= 32'b0;
        end else begin
            if (!flushed) begin
                prvinstr_addr <= untaken_addr;
            end
        end
    end

    // -- ------------------------------------------------------------------------
    // -- Program counter source selection {selects b/t (incr_addr, branch_addr, prvinstr_addr)}
    // -- ------------------------------------------------------------------------
    always @(*) begin
        PCSrc = 2'b00;
        Taken = 1'b0;

        if ((prev_branch == 3'b101) && flushed) begin
            PCSrc = 2'b10;  // recovery from misprediction
        end else if ((curr_branch == 3'b101) || (curr_branch == 3'b110)) begin
            Taken = take_branch;

            if ((take_branch == 1'b1) || (curr_branch[0] == 1'b0)) begin
                PCSrc = 2'b01;  // predicted taken
            end else begin
                PCSrc = 2'b00;  // predicted not taken
            end
        end
    end

endmodule