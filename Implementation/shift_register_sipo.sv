/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: shift_register_sipo.sv
//|
*/

module shift_register_sipo (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       shift_en,
    input  logic       serial_in,
    output logic [7:0] parallel_out
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            parallel_out <= '0;
        else if (shift_en)
            parallel_out <= {parallel_out[6:0], serial_in};
    end

endmodule
