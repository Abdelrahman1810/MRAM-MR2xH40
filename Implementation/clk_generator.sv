/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: clk_generator.sv
//|
*/
module clk_generator (
    input  logic  RST_n,
    input  logic  clk_x2,
    output logic  ref_clk
);
always @(posedge clk_x2 or negedge RST_n) begin
    if (~RST_n)
        ref_clk = 1;
    else
        ref_clk = ~ref_clk;
end
endmodule