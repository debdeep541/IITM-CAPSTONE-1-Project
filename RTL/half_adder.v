// ============================================================
// Module: half_adder
// Description: Standard Half Adder (HA) for Wallace Tree
// ============================================================
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire cout
);
    assign sum  = a ^ b;
    assign cout = a & b;
endmodule
