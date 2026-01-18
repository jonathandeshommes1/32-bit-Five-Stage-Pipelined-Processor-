// -- NOT ASIC-synthesizable reg [31:0] ram_array32x32 [0:31];
// -- OpenSTA cannot parse memory arrays at all.
// -- memory initialization blocks are simulation-only in ASIC flows.
// -- OpenROAD requires pure gate-level logic after synthesis.
// -- register file was flattened into flip-flops and muxes but RAM was inferred as a memory (not accepted)
// -- Yosys decides this is not a RAM, but a bank of registers + muxes (based on how the array initialized)
// -- Infers a SRAM macro (all memrories must be register-based) yosys detects memory
// -- designed with flattened ASIC friendly, FF-based ROM (allowing yosys to synthesize into FFs)(instead of BRAM macros)

module ram32x32 (
    input         clk,
    input         reset,
    input         write_en,
    input         read_en,
    input  [31:0] addr,
    input  [31:0] data_write,
    output reg [31:0] data_read

);

    // 32 x 32-bit RAM
    reg [31:0] ram_array32x32 [0:31];

    integer addr_int;

    // -------------------------------------------------
    // Address decode (combinational)
    // -------------------------------------------------
    always @(*) begin
        addr_int = addr[4:0];
    end

    // -------------------------------------------------
    // Synchronous write (posedge clk)(reset asynchronous to clk)
    // -------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            ram_array32x32[0]  = 32'h00000008;
            ram_array32x32[1]  = 32'h00000004;
            ram_array32x32[2]  = 32'h00000002;
            ram_array32x32[3]  = 32'h00000001;
            ram_array32x32[4]  = 32'h00000000;
            ram_array32x32[5]  = 32'h00000000;
            ram_array32x32[6]  = 32'h00000000;
            ram_array32x32[7]  = 32'h00000000;
            ram_array32x32[8]  = 32'h00000000;
            ram_array32x32[9]  = 32'h00000000;
            ram_array32x32[10] = 32'h00000000;
            ram_array32x32[11] = 32'h00000000;
            ram_array32x32[12] = 32'h00000000;
            ram_array32x32[13] = 32'h00000000;
            ram_array32x32[14] = 32'h00000000;
            ram_array32x32[15] = 32'h00000000;
            ram_array32x32[16] = 32'h00000000;
            ram_array32x32[17] = 32'h00000000;
            ram_array32x32[18] = 32'h00000000;
            ram_array32x32[19] = 32'h00000000;
            ram_array32x32[20] = 32'h00000000;
            ram_array32x32[21] = 32'h00000000;
            ram_array32x32[22] = 32'h00000000;
            ram_array32x32[23] = 32'h00000000;
            ram_array32x32[24] = 32'h00000000;
            ram_array32x32[25] = 32'h00000000;
            ram_array32x32[26] = 32'h00000000;
            ram_array32x32[27] = 32'h00000000;
            ram_array32x32[28] = 32'h00000000;
            ram_array32x32[29] = 32'h00000000;
            ram_array32x32[30] = 32'h00000000;
            ram_array32x32[31] = 32'h00000000;
        end 
        else if (write_en) begin
            ram_array32x32[addr_int] <= data_write;
        end
    end

    // -------------------------------------------------
    // Synchronous read (negedge clk)
    // -------------------------------------------------
    always @(negedge clk or posedge reset) begin
        if (reset) begin
            data_read <= 32'b0;
        end
        else if (read_en) begin
            data_read <= ram_array32x32[addr_int];
        end
    end
    
endmodule