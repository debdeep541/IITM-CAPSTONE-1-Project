// ============================================================
// Module: cla_adder_16
// Description: 16-bit Carry Lookahead Adder (CLA)
//              Used as the final adder in the Wallace Tree
// ============================================================
module cla_adder_16 (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        cin,
    output wire [15:0] sum,
    output wire        cout
);
    // Generate and Propagate signals
    wire [15:0] g, p;
    wire [16:0] c;

    assign c[0] = cin;

    // Generate G and P for each bit
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : gen_gp
            assign g[i] = a[i] & b[i];
            assign p[i] = a[i] ^ b[i];
        end
    endgenerate

    // 4-bit CLA groups (4 groups of 4 bits)
    // Group 0: bits [3:0]
    wire g0, p0, g1, p1, g2, p2, g3, p3;

    assign g0 = g[0] | (p[0] & g[1]    ) | (p[0] & p[1] & g[2]    ) | (p[0] & p[1] & p[2] & g[3]    );
    assign p0 = p[0] & p[1] & p[2] & p[3];
    assign c[1]  = g[0] | (p[0] & c[0]);
    assign c[2]  = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0]);
    assign c[3]  = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c[0]);
    assign c[4]  = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]) | (p[3] & p[2] & p[1] & p[0] & c[0]);

    // Group 1: bits [7:4]
    assign g1 = g[4] | (p[4] & g[5]    ) | (p[4] & p[5] & g[6]    ) | (p[4] & p[5] & p[6] & g[7]    );
    assign p1 = p[4] & p[5] & p[6] & p[7];
    assign c[5]  = g[4] | (p[4] & c[4]);
    assign c[6]  = g[5] | (p[5] & g[4]) | (p[5] & p[4] & c[4]);
    assign c[7]  = g[6] | (p[6] & g[5]) | (p[6] & p[5] & g[4]) | (p[6] & p[5] & p[4] & c[4]);
    assign c[8]  = g[7] | (p[7] & g[6]) | (p[7] & p[6] & g[5]) | (p[7] & p[6] & p[5] & g[4]) | (p[7] & p[6] & p[5] & p[4] & c[4]);

    // Group 2: bits [11:8]
    assign g2 = g[8] | (p[8] & g[9]    ) | (p[8] & p[9] & g[10]   ) | (p[8] & p[9] & p[10] & g[11]   );
    assign p2 = p[8] & p[9] & p[10] & p[11];
    assign c[9]  = g[8]  | (p[8]  & c[8]);
    assign c[10] = g[9]  | (p[9]  & g[8])  | (p[9]  & p[8]  & c[8]);
    assign c[11] = g[10] | (p[10] & g[9])  | (p[10] & p[9]  & g[8])  | (p[10] & p[9]  & p[8]  & c[8]);
    assign c[12] = g[11] | (p[11] & g[10]) | (p[11] & p[10] & g[9])  | (p[11] & p[10] & p[9]  & g[8])  | (p[11] & p[10] & p[9] & p[8] & c[8]);

    // Group 3: bits [15:12]
    assign g3 = g[12] | (p[12] & g[13]   ) | (p[12] & p[13] & g[14]   ) | (p[12] & p[13] & p[14] & g[15]   );
    assign p3 = p[12] & p[13] & p[14] & p[15];
    assign c[13] = g[12] | (p[12] & c[12]);
    assign c[14] = g[13] | (p[13] & g[12]) | (p[13] & p[12] & c[12]);
    assign c[15] = g[14] | (p[14] & g[13]) | (p[14] & p[13] & g[12]) | (p[14] & p[13] & p[12] & c[12]);
    assign c[16] = g[15] | (p[15] & g[14]) | (p[15] & p[14] & g[13]) | (p[15] & p[14] & p[13] & g[12]) | (p[15] & p[14] & p[13] & p[12] & c[12]);

    // Final sum
    generate
        for (i = 0; i < 16; i = i + 1) begin : gen_sum
            assign sum[i] = p[i] ^ c[i];
        end
    endgenerate

    assign cout = c[16];

endmodule
