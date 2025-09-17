/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: memory_array.sv
//|
*/

import shared_pkg::*;

module memory_array (
    input logic         clk,
    input logic         rst_n,
    input logic         wr_en,
    input logic         rd_en,
    input byte          mem_write_data,
    input logic [23:0]  mem_address,
    input logic         BP0,
    input logic         BP1,

    output logic        valid,
    output byte         mem_read_data
);

logic valid_reg_wr_1/*, valid_reg_wr_2, valid_reg_wr_3, valid_reg_wr_4*/;
logic valid_reg_rd_1/*, valid_reg_rd_2, valid_reg_rd_3, valid_reg_rd_4*/;
logic IsAreaProtected;
assign IsAreaProtected = area_protected(mem_address, BP0, BP1);
reg [7:0] mem_Array_i [0:(2**ADDRESS_SIZE)-1];

always @(posedge clk or negedge rst_n) begin
    if (rst_n & wr_en) begin
        if (IsAreaProtected===0) begin
            valid_reg_wr_1 <= 1;
            if (mem_address < 24'h08_00_00)
                mem_Array_i[mem_address] = mem_write_data;
        end
    end else begin
        valid_reg_wr_1 <= 0;
    end

    if(wr_en & rd_en)
        valid_reg_wr_1 <= 0;
end    

always @(*) begin
    if (rst_n & rd_en) begin
        valid_reg_rd_1 = 1;
        if (mem_address < 24'h08_00_00)
            mem_read_data  = mem_Array_i[mem_address];
    end else begin
        valid_reg_rd_1 = 0;
    end

    if(wr_en & rd_en)
        valid_reg_rd_1 = 0;
end    

// always @(posedge clk or negedge rst_n) begin
//     valid_reg_rd_2 <= valid_reg_rd_1;
//     valid_reg_rd_3 <= valid_reg_rd_2;
//     valid_reg_rd_4 <= valid_reg_rd_3;

//     valid_reg_wr_2 <= valid_reg_wr_1;
//     valid_reg_wr_3 <= valid_reg_wr_2;
//     valid_reg_wr_4 <= valid_reg_wr_3;
// end    

assign valid = valid_reg_rd_1 | valid_reg_wr_1;

function bit area_protected(input logic [23:0] address, input logic BP0, input logic BP1);
    logic [23:0] start_protected_address;

    case ({BP1, BP0})
        2'b00: begin
            return 0;
        end 
        2'b01: begin
            start_protected_address = (2**ADDRESS_SIZE) - (2**ADDRESS_SIZE)/4;
            if (address < start_protected_address)
                return 0;
            else 
                return 1;
        end 
        2'b10: begin
            start_protected_address = (2**ADDRESS_SIZE) - (2**ADDRESS_SIZE)/2;
            if (address < start_protected_address)
                return 0;
            else 
                return 1;
        end 
        2'b11: begin
            return 1;
        end 
        default: begin
            return 1;
        end
    endcase
endfunction

endmodule