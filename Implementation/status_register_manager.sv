/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: status_register_manager.sv
//|
*/

import shared_pkg::*;
`define R0      0
`define WEL     1
`define BP0     2
`define BP1     3
`define R1      4
`define R2      5
`define R3      6
`define SRWD    7

module status_register_manager (
    input logic         SCK,
    input logic         CS,
    input logic         RST_n,
    input logic         clk_x2,
    input logic         done,
    input logic         WP,
    input logic         HOLD,
    input logic         SLEEP_MODE,
    output logic        WEL,
    input command_e     command,
    input byte          read_byte,
    output byte         SR,
    output logic        BP0,
    output logic        BP1 
);

    logic SRWD;
    logic BP0_reg_1, BP1_reg_1, WEL_reg_1, SRWD_reg_1;
    logic BP0_reg_2, BP1_reg_2, WEL_reg_2, SRWD_reg_2;
    byte  SR_reg_1;
    byte  SR_reg_2;

    always @(posedge clk_x2 or negedge RST_n) begin
        if (~RST_n) begin
            reset();
        end else if (SLEEP_MODE == 0) begin
            case (command)
                write_enable: begin
                    if(done) write_enable_bit(1);
                end
                write_disable: begin
                    if(done) write_enable_bit(0);
                end
                read_status_register: begin
                end
                write_status_register: begin
                    if (done)
                        write_status_register(read_byte);
                end 
            endcase
        end

        BP0_reg_2   <= BP0_reg_1;
        BP1_reg_2   <= BP1_reg_1;
        WEL_reg_2   <= WEL_reg_1;
        SRWD_reg_2  <= SRWD_reg_1;
        SR_reg_2    <= SR_reg_1;
        update_SR();
    end

    assign BP0  = BP0_reg_2;
    assign BP1  = BP1_reg_2;
    assign WEL  = WEL_reg_2;
    assign SRWD = SRWD_reg_2;
    assign SR   = SR_reg_2;

    function void write_enable_bit(bit enable);
        WEL_reg_1 <= enable;
    endfunction

    function void write_status_register(byte SR_);
        if (sr_writable()) begin
            BP0_reg_1     <= SR_[`BP0];
            BP1_reg_1     <= SR_[`BP1];
            SRWD_reg_1    <= SR_[`SRWD];
        end
    endfunction

    function bit sr_writable();
        if (WEL) 
            case (SRWD)
                1'b0: return 1;
                1'b1: return WP;
            endcase
        else
            return 0;
    endfunction

    function void reset();
        BP0_reg_1   <= 0;
        BP1_reg_1   <= 0;
        WEL_reg_1   <= 0;
        SRWD_reg_1  <= 0;
        BP0_reg_2   <= 0;
        BP1_reg_2   <= 0;
        WEL_reg_2   <= 0;
        SRWD_reg_2  <= 0;
        update_SR();
    endfunction

    function void update_SR();
        SR_reg_1[`R0]     <= 0;
        SR_reg_1[`WEL]    <= WEL_reg_1;
        SR_reg_1[`BP0]    <= BP0_reg_1;
        SR_reg_1[`BP1]    <= BP1_reg_1;
        SR_reg_1[`R1]     <= 0;
        SR_reg_1[`R2]     <= 0;
        SR_reg_1[`R3]     <= 0;
        SR_reg_1[`SRWD]   <= SRWD_reg_1;
    endfunction
endmodule