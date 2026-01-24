//=============================================================
// Description : Top-level module for a 32-bit pipelined LEGv8
//               processor with branch prediction, hazard
//               detection, forwarding, and full datapath.
//=============================================================

module top_level_design (
    input  wire clk_t,
    input  wire reset_t,
    output wire output_t
);

    //------------------------------------------------------------------
    // Auxiliary / Internal Signals
    // Used to interconnect or pass signals between instantiated sub-modules
    //------------------------------------------------------------------
    wire [31:0] pc_out;

    //ROM output
    wire [31:0] instruction;

    //PC adder + 4
    wire [31:0] incr_addr;

    //prediction unit output
    wire Taken;
    wire [1:0] PCSrc;
    wire [31:0] prvinstr_addr;


    //------------------------------------------------------------------
    // IF / ID Stage
    //------------------------------------------------------------------
    //IF/ID buffer outputs
    wire IF_ID_Taken;
    wire [31:0] IF_ID_pc_addr;
    wire [31:0] IF_ID_instr;

    //instruction handler outputs
    wire [5:0]  opcode;
    wire [31:0] imm_value;
    wire [4:0]  reg2Loc1;
    wire [4:0]  reg1Loc;
    wire [4:0]  reg2Loc2;
    wire        Reg2Loc;

    //reg2loc mux out
    wire [4:0] reg2Loc_out;

    //register outputs
    wire [31:0] reg1_data;
    wire [31:0] reg2_data;

    //control unit outputs
    wire [10:0] ctrl_line;

    //hazard detection unit
    wire Stall;
    wire pc_en;
    wire IF_ID_wen;

    //control_hazard_unit
    wire IF_Flush;

    //stall mux output
    wire [10:0] stallmux_out;


    //------------------------------------------------------------------
    // Execute Stage
    //------------------------------------------------------------------
    //ID/EX buffer outputs
    wire [3:0] MEM;
    wire [1:0] WB;

    wire [31:0] ID_EX_pc_addr;
    wire [31:0] ID_EX_reg1_d;
    wire [31:0] ID_EX_reg2_d;
    wire [31:0] ID_EX_Imm;
    wire [4:0]  ID_EX_Rn;
    wire [4:0]  ID_EX_Rm;
    wire [4:0]  ID_EX_Rd;

    //control signals for current stage
    wire ALUSrc;
    wire [2:0] ALUOp;

    //forwarding unit outputs
    wire [1:0] ForwardA;
    wire [1:0] ForwardB;
    wire [1:0] ForwardC;

    //Forward A mux output
    wire [31:0] operand1;

    //Forward B mux output
    wire [31:0] operand2;

    //Forward C mux output (updated data to store to memory)
    wire [31:0] operand3;

    //Forward D mux output (resolve dependent on stur)
    wire [31:0] operand4;

    //Forward E mux output (resolve dependent on stur)
    wire [31:0] operand5;

    //alu outputs
    wire zero_result;
    wire [31:0] alu_result;

    //branch adder
    wire [31:0] branch_addr;


    //------------------------------------------------------------------
    // Memory Write Stage
    //------------------------------------------------------------------
    //EX/MEM buffer outputs
    wire [1:0]  EX_MEM_WB;
    wire [31:0] EX_MEM_baddr;
    wire        EX_MEM_zero;
    wire [31:0] EX_MEM_alur;
    wire [31:0] write_data;
    wire [4:0]  EX_MEM_Rd;

    //control signals for current stage
    wire Uncbranch;
    wire Branch;
    wire MemRead;
    wire MemWrite;

    //RAM outputs
    wire [31:0] data_read;

    //branch mux out
    wire [31:0] next_instr;


    //------------------------------------------------------------------
    // Write-Back Stage
    //------------------------------------------------------------------
    //MEM/WB buffer outputs
    wire [31:0] MEM_WB_memd;
    wire [31:0] MEM_WB_alur;
    wire [4:0]  MEM_WB_Rd;

    //control signals for current stage
    wire MemToReg;
    wire RegWrite;

    //reg write source mux out
    wire [31:0] regw_data;

    //sign-extent 5-bit instruction to 32-bit data
    wire [31:0] operand32bit;


    //------------------------------------------------------------------
    // Instruction Fetch Stage
    //------------------------------------------------------------------

    assign operand32bit = {27'b0, instruction[24:20]};

    // adder instantiation (calculate branch target address)
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    adder_n addb_inst (
        .cin(1'b0),
        .x1(pc_out),
        .x2(operand32bit),
        .y(branch_addr)
    );

    //PC source mux2x1 instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    mx4x1 mx4_inst (
        .sel(PCSrc),
        .x1(incr_addr),
        .x2(branch_addr),
        .x3(prvinstr_addr),
        .x4(32'b0),
        .y(next_instr)
    );

    // PC instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    PC pc_inst (
        .clk(clk_t),
        .reset(reset_t),
        .en(pc_en),
        .pc_in(next_instr),
        .pc_out(pc_out)
    );

    // adder instantiation (instr increment calc)
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    adder_n addpc_inst (
        .cin(1'b0),
        .x1(pc_out),
        .x2(32'h00000001),
        .y(incr_addr)
    );

    // ROM instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    rom64x32 rom_inst (
        .reset(reset_t),
        .addr(pc_out),
        .instr(instruction)
    );

    // branch prediction instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    bprediction_unit bpred_inst (
        .clk(clk_t),
        .rst(reset_t),
        .pc_out(pc_out),
        .prev_branch(IF_ID_instr[30:28]),
        .curr_branch(instruction[30:28]),
        .flushed(IF_Flush),
        .pc_incr(incr_addr),
        .branch_addr(branch_addr),

        .Taken(Taken),
        .PCSrc(PCSrc),
        .prvinstr_addr(prvinstr_addr)
    );


    //------------------------------------------------------------------
    // Instruction Decode Stage
    //------------------------------------------------------------------

    //IF/ID Pipeline Register
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    IF_ID_BUFFER ifid_inst (
        .clk(clk_t),
        .rs(reset_t),
        .en(IF_ID_wen),
        .Taken(Taken),
        .Flush(IF_Flush),
        .IF_ID_Taken(IF_ID_Taken),
        .pc_out(pc_out),
        .instruction(instruction),
        .IF_ID_pc_addr(IF_ID_pc_addr),
        .IF_ID_instr(IF_ID_instr)
    );

    //control hazard unit instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    control_hazard_unit ctrHa_inst (
        .Branch(ctrl_line[8]),
        .IF_ID_Taken(IF_ID_Taken),
        .reg1_data(reg1_data),
        .reg1_addr(reg1Loc),

        .ID_EX_Rd(ID_EX_Rd),
        .idex_RegWrite(WB[0]),
        .alu_result(alu_result),

        .EX_MEM_Rd(EX_MEM_Rd),
        .exmem_RegWrite(EX_MEM_WB[0]),
        .EX_MEM_alur(EX_MEM_alur),

        .MEM_WB_Rd(MEM_WB_Rd),
        .memwb_RegWrite(RegWrite),
        .MEM_WB_alur(MEM_WB_alur),

        .IF_Flush(IF_Flush)
    );

    //Instruction handler instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    instr_handler ihand_inst (
        .instr(IF_ID_instr),
        .opcode(opcode),
        .imm_value(imm_value),
        .reg2Loc1(reg2Loc1),
        .reg1Loc(reg1Loc),
        .reg2Loc2(reg2Loc2),
        .Reg2Loc(Reg2Loc)
    );

    //reg2loc 2x1 5bits multiplexer instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    mux2x1 #(.N(5)) mux1_inst (
        .sel(Reg2Loc),
        .x1(reg2Loc1),
        .x2(reg2Loc2),
        .y(reg2Loc_out)
    );

    //Register file instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    register_file rfile_inst (
        .clk(clk_t),
        .reset(reset_t),
        .write_en(RegWrite),
        .reg1_addr(reg1Loc),
        .reg2_addr(reg2Loc_out),
        .write_addr(MEM_WB_Rd),
        .write_data(regw_data),
        .reg1_data(reg1_data),
        .reg2_data(reg2_data)
    );

    //Hazard detection unit instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    hazardDetection_unit hdecu_inst (
        .ID_EX_MemRead(MEM[1]),
        .IF_ID_Rn(reg1Loc),
        .IF_ID_Rm(reg2Loc_out),
        .ID_EX_Rd(ID_EX_Rd),
        .Reg2Loc(Reg2Loc),
        .branch_check(IF_ID_instr[30:28]),

        .Stall(Stall),
        .pc_en(pc_en),
        .IF_ID_wen(IF_ID_wen)
    );

    //Control unit instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    control_unit contr_inst (
        .opcode(opcode),
        .ctrl_line(ctrl_line)
    );

    //Mux instantiation for stall selection( control for instruction stalled or 0)
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    mux2x1 #(.N(11)) stlmux_ins (
        .sel(Stall),
        .x1(ctrl_line),
        .x2(10'b0),
        .y(stallmux_out)
    );


    //-------------------------------------------------------------------
    // Instruction Execute Stage
    //-------------------------------------------------------------------

    //ID/EX Pipeline Register
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    ID_EX_BUFFER idex_inst (
        .clk(clk_t),
        .rs(reset_t),
        .ctrl_line(stallmux_out),
        .IF_ID_pc_addr(IF_ID_pc_addr),
        .reg1_data(reg1_data),
        .reg2_data(reg2_data),
        .reg1Loc(reg1Loc),
        .reg2Loc1(reg2Loc1),
        .IF_ID_Imm(imm_value),
        .IF_ID_Rd(reg2Loc2),

        .MEM(MEM),
        .WB(WB),
        .ID_EX_reg1_d(ID_EX_reg1_d),
        .ID_EX_reg2_d(ID_EX_reg2_d),
        .ID_EX_Imm(ID_EX_Imm),
        .ID_EX_Rn(ID_EX_Rn),
        .ID_EX_Rm(ID_EX_Rm),
        .ID_EX_Rd(ID_EX_Rd),

        .ALUSrc(ALUSrc),
        .ALUOp(ALUOp)
    );

    //Forward Unit instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    forwarding_unit forwdu_inst (
        .ALUSrc(ALUSrc),
        .ID_EX_Rn(ID_EX_Rn),
        .ID_EX_Rm(ID_EX_Rm),
        .ID_EX_Rd(ID_EX_Rd),

        .EX_MEM_RegWrite(EX_MEM_WB[0]),
        .ID_EX_MemRead(MEM[0]),
        .EX_MEM_MemWrite(MemWrite),
        .EX_MEM_Rd(EX_MEM_Rd),

        .MEM_WB_RegWrite(RegWrite),
        .MEM_WB_Rd(MEM_WB_Rd),

        .dHazard1_detect(), // unused in Verilog
        .dHazard2_detect(),
        .dHazard3_detect(),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB),
        .ForwardC(ForwardC)
    );

    //operand1 mux4x1 controlled by forwardA line
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    mx4x1 mxA_inst (
        .sel(ForwardA),
        .x1(ID_EX_reg1_d),
        .x2(EX_MEM_alur),
        .x3(regw_data),
        .x4(32'b0),
        .y(operand1)
    );

    //operand2 mux4x1 controlled by forwardB line
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    mx4x1 mxB_inst (
        .sel(ForwardB),
        .x1(ID_EX_reg2_d),
        .x2(EX_MEM_alur),
        .x3(regw_data),
        .x4(ID_EX_Imm),
        .y(operand2)
    );

    //operand3 mux4x1 controlled by forwardC line(updated data to store to memory)
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    mx4x1 mxC_inst (
        .sel(ForwardC),
        .x1(ID_EX_reg2_d),
        .x2(EX_MEM_alur),
        .x3(regw_data),
        .x4(32'b0),
        .y(operand3)
    );

    //ALU unit instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    alu_unit alu_inst (
        .alu_op(ALUOp),
        .operand1(operand1),
        .operand2(operand2),
        .zero_result(zero_result),
        .alu_result(alu_result)
    );


    //-------------------------------------------------------------------
    // Memory Write / Read Stage
    //-------------------------------------------------------------------
    //EX/MEM Pipeline Register
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    EX_MEM_BUFFER exmem_inst (
        .clk(clk_t),
        .rs(reset_t),
        .MEM(MEM),
        .WB(WB),
        .branch_addr(branch_addr),
        .zero_result(zero_result),
        .alu_result(alu_result),
        .ID_EX_reg2_d(operand3),
        .ID_EX_Rd(ID_EX_Rd),

        .EX_MEM_WB(EX_MEM_WB),
        .EX_MEM_baddr(EX_MEM_baddr),
        .EX_MEM_zero(EX_MEM_zero),
        .EX_MEM_alur(EX_MEM_alur),
        .write_data(write_data),
        .EX_MEM_Rd(EX_MEM_Rd),

        .Uncbranch(Uncbranch),
        .Branch(Branch),
        .MemRead(MemRead),
        .MemWrite(MemWrite)
    );

    //RAM data memory instantiation
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    ram32x32 ram_inst (
        .clk(clk_t),
        .reset(reset_t),
        .write_en(MemWrite),
        .read_en(MemRead),
        .addr(EX_MEM_alur),
        .data_write(write_data),
        .data_read(data_read)
    );


    //-------------------------------------------------------------------
    // Write-Back Stage
    //-------------------------------------------------------------------
    //MEM/WB Pipeline Register
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    MEM_WB_BUFFER memwb_inst (
        .clk(clk_t),
        .rs(reset_t),
        .EX_MEM_WB(EX_MEM_WB),

        .data_read(data_read),
        .EX_MEM_alur(EX_MEM_alur),
        .EX_MEM_Rd(EX_MEM_Rd),

        .MEM_WB_memd(MEM_WB_memd),
        .MEM_WB_alur(MEM_WB_alur),
        .MEM_WB_Rd(MEM_WB_Rd),

        .MemToReg(MemToReg),
        .RegWrite(RegWrite)
    );

    //regwrite source mux2x1
    (* keep_hierarchy = "yes", dont_touch = "true" *)
    mux2x1 mux3_inst (
        .sel(MemToReg),
        .x1(MEM_WB_alur),
        .x2(MEM_WB_memd),
        .y(regw_data)
    );


    //------------------------------------------------------------------
    // OUTPUT ASSIGNMENT
    //------------------------------------------------------------------
    assign output_t  = zero_result;

endmodule
