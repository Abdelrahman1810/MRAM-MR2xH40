/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: shift_register_piso.sv
//|
*/

module shift_register_piso (
    input  logic          clk,         
    input  logic          rst_n,       
    input  logic          load,        
    input  logic          shift_en,    
    input  logic [7:0]    parallel_in,  
    output logic          serial_out   
);

    logic [7:0] shift_reg;

    always_ff @(negedge clk or negedge rst_n) begin
        if (~rst_n)
            shift_reg <= '0;
        else if (load)
            shift_reg <= parallel_in;                 
        else if (shift_en)
            shift_reg <= {shift_reg[6:0], 1'b0};     
    end

    assign serial_out = shift_reg[7]; 

endmodule
