// - supports a 6-bit address line
// - implements a 64-word x 32-bit Read-Only Memory (ROM)
// - Supports asynchromnous reads
// - Made from a one-dimensional array of [31:0] elements
module rom64x32 (
    input         reset,
    input  [31:0] addr,
    output [31:0] instr
);

    // 64 x 32-bit ROM
    reg [31:0] rom [0:63];
    
    integer i;
    always @(posedge reset) begin
        rom[0]  = 32'h00000000;  // NON
        rom[1]  = 32'h42000140;  // LDUR r0, [r10, #0]
        rom[2]  = 32'h42100141;  // LDUR r1, [r10, #1]
        rom[3]  = 32'h12008002;  // ADD r2, r0, r1
        rom[4]  = 32'h32000142;  // STUR r2, [r10, #0]
        rom[5]  = 32'h12010002;  // ADD r2, r0, r2
        rom[6]  = 32'h22100003;  // ADDI r3, r0, #1
        rom[7]  = 32'h32100142;  // STUR r2, [r10, #1]
        rom[8]  = 32'h32200143;  // STUR r3, [r10, #2]
        rom[9]  = 32'h14008002;  // SUB r2, r0, r1
        rom[10] = 32'h24100003;  // SUBI r3, r0, #1
        rom[11] = 32'h32300142;  // STUR r2, [r10, #3]
        rom[12] = 32'h32400143;  // STUR r3, [r10, #4]
        rom[13] = 32'h1A008002;  // LSR r2, r0, r1
        rom[14] = 32'h2C100003;  // RSL r3, r0, #1
        rom[15] = 32'h32500142;  // STUR r2, [r10, #5]
        rom[16] = 32'h32600143;  // STUR r3, [r10, #6]
        rom[17] = 32'h42000140;  // LDUR r0, [r10, #0]
        rom[18] = 32'h42100141;  // LDUR r1, [r10, #1]
        rom[19] = 32'h42200142;  // LDUR r2, [r10, #2]
        rom[20] = 32'h42300143;  // LDUR r3, [r10, #3]
        rom[21] = 32'h42400144;  // LDUR r4, [r10, #4]
        rom[22] = 32'h42500145;  // LDUR r5, [r10, #5]
        rom[23] = 32'h42600146;  // LDUR r6, [r10, #6]
        rom[24] = 32'h5E3000C0;  // CBZ r6, #3
        rom[25] = 32'h5E3000E0;  // CBZ r7, #3
        rom[26] = 32'h00000001;  // NON
        rom[27] = 32'h00000002;  // NON
        rom[28] = 32'h6E300000;  // B #3
        rom[29] = 32'h00000003;  // NON
        rom[30] = 32'h00000004;  // NON
        rom[31] = 32'h12030060;  // ADD r0, r3, r6

        // remaining locations default to zero
        for (i = 32; i < 64; i = i + 1) begin
            rom[i] = 32'b0; 
        end     
    end

    // asynchronous read
    assign instr = rom[addr[5:0]];

endmodule