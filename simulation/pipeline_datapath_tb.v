// - self-checking testbench
// -`timescale 1ms/1ms

module pipeline_datapath_tb;

    // Clock period
    parameter CLOCK_PERIOD = 1000; // in ms

    // Signals to connect to DUT
    reg clk_t;
    reg reset_t;

    wire [31:0] address_t;
    wire [31:0] instrt_t;
    wire [5:0]  opcode_t;
    wire [31:0] operand1_t;
    wire [31:0] operand2_t;
    wire [31:0] immediate_t;
    wire [31:0] ALUresult_t;

    wire [31:0] memWriteD_t;
    wire [31:0] memReadD_t;
    wire [31:0] regWriteaddr_t;
    wire [31:0] regWriteD_t;

    wire [31:0] reg0D_t;
    wire [31:0] reg1D_t;
    wire [31:0] reg2D_t;
    wire [31:0] reg3D_t;
    wire [31:0] reg4D_t;
    wire [31:0] reg5D_t;
    wire [31:0] reg6D_t;

    wire [31:0] mem0D_t;
    wire [31:0] mem1D_t;
    wire [31:0] mem2D_t;
    wire [31:0] mem3D_t;
    wire [31:0] mem4D_t;
    wire [31:0] mem5D_t;
    wire [31:0] mem6D_t;

    // DUT instantiation
    top_level_design dut (
        .clk_t(clk_t),
        .reset_t(reset_t),
        .output_t(), 
        .address_t(address_t),
        .instrt_t(instrt_t),
        .opcode_t(opcode_t),
        .operand1_t(operand1_t),
        .operand2_t(operand2_t),
        .immediate_t(immediate_t),
        .ALUresult_t(ALUresult_t),
        .memWriteD_t(memWriteD_t),
        .memReadD_t(memReadD_t),
        .regWriteaddr_t(regWriteaddr_t),
        .regWriteD_t(regWriteD_t),
        .reg0D_t(reg0D_t),
        .reg1D_t(reg1D_t),
        .reg2D_t(reg2D_t),
        .reg3D_t(reg3D_t),
        .reg4D_t(reg4D_t),
        .reg5D_t(reg5D_t),
        .reg6D_t(reg6D_t),
        .mem0D_t(mem0D_t),
        .mem1D_t(mem1D_t),
        .mem2D_t(mem2D_t),
        .mem3D_t(mem3D_t),
        .mem4D_t(mem4D_t),
        .mem5D_t(mem5D_t),
        .mem6D_t(mem6D_t)
    );

    // Clock generation
    initial clk_t = 0;
    always #(CLOCK_PERIOD/2) clk_t = ~clk_t;

    // Stimulus process
    initial begin
        // Reset sequence
        reset_t = 1;
        #500;
        reset_t = 0;

        // Run simulation for 38 seconds
        #38000;

        // Check expected values
        if (reg0D_t !== 32'h0000000c) $fatal("Register R0 has the wrong value");
        if (reg1D_t !== 32'h00000014) $fatal("Register R1 has the wrong value");
        if (reg2D_t !== 32'h00000009) $fatal("Register R2 has the wrong value");
        if (reg3D_t !== 32'h00000004) $fatal("Register R3 has the wrong value");
        if (reg4D_t !== 32'h00000007) $fatal("Register R4 has the wrong value");
        if (reg5D_t !== 32'h00000080) $fatal("Register R5 has the wrong value");
        if (reg6D_t !== 32'h00000004) $fatal("Register R6 has the wrong value");

        if (mem0D_t !== 32'h0000000c) $fatal("Memory addr0 has the wrong value");
        if (mem1D_t !== 32'h00000014) $fatal("Memory addr1 has the wrong value");
        if (mem2D_t !== 32'h00000009) $fatal("Memory addr2 has the wrong value");
        if (mem3D_t !== 32'h00000004) $fatal("Memory addr3 has the wrong value");
        if (mem4D_t !== 32'h00000007) $fatal("Memory addr4 has the wrong value");
        if (mem5D_t !== 32'h00000080) $fatal("Memory addr5 has the wrong value");
        if (mem6D_t !== 32'h00000004) $fatal("Memory addr6 has the wrong value");

        // End simulation
        $display("All assertions passed!");
        $finish;
    end

endmodule