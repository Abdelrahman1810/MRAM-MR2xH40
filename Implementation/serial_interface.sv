/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: serial_interface.sv
//|
*/

import shared_pkg::*;

module serial_interface (
    input   logic SCK,
    input   logic CS,
    input   logic RST_n,
    input   logic clk_x2,
    input   logic HOLD,
    input   logic SI,
    output  logic SO,

    input   logic       direction, // 1=> read, 0=> write
    input   byte        write_byte,
    output  command_e   command,
    output  byte        read_byte,
    output  logic       done
);

state_e     state;
logic [2:0] counter;

logic done_reg_1;
logic done_reg_2;
logic done_reg_3;
logic SO_reg;
byte  write_byte_reg;
byte  read_byte_reg_1;
logic interrupt_n;

assign interrupt_n = RST_n & HOLD;
assign SO = (direction == 1 & CS == 0)? SO_reg : 1'bZ;

always @(negedge SCK or negedge interrupt_n or posedge CS) begin
    if (~interrupt_n | CS )
        state <= CS_HIGH;
    else 
        case (state)
            CS_HIGH: begin
                if (CS == 0) 
                    state <= COMMAND;
                else
                    state <= CS_HIGH;
            end 
            COMMAND: begin
                if (counter == 0)
                    state <= ONE_BYTE;
                else
                    state <= COMMAND;
            end 
            ONE_BYTE: begin
                if (CS == 1)
                    state <= COMMAND;
                else
                    state <= ONE_BYTE;
            end 
            default: begin
                state <= CS_HIGH;
            end
        endcase
end

always @(posedge SCK or negedge interrupt_n) begin
    done_reg_3 <= done_reg_2;
    if (~interrupt_n | CS)
        counter <= 0;
    else
        counter <= counter + 1;
end

shift_register_piso piso(
    /*input  logic          */.clk(SCK),         
    /*input  logic          */.rst_n(interrupt_n),       
    /*input  logic          */.load(done_reg_3),        
    /*input  logic          */.shift_en(direction & !CS),    
    /*input  logic [7:0]    */.parallel_in(write_byte),  
    /*output logic          */.serial_out(SO_reg)   
);

shift_register_sipo sipo(
    /*input  logic       */.clk(SCK),
    /*input  logic       */.rst_n(interrupt_n),
    /*input  logic       */.shift_en(!CS),
    /*input  logic       */.serial_in(SI),
    /*output logic [7:0] */.parallel_out(read_byte_reg_1)
);

always @(posedge clk_x2 or negedge interrupt_n) begin
    if (~interrupt_n | CS) begin
        done_reg_2 <= 0;
        done_reg_1 <= 0;
    end else begin
        done_reg_1 <= (counter == 3'd7)? 1:0;
        done_reg_2 <= done_reg_1;
    end
end

always @(*) begin
    if (CS) 
        command = no_operation;
    else if (~interrupt_n) 
        command = interrupt_op;
    else if (state == COMMAND & done_reg_2) 
        command = command_e'(read_byte);
    else 
        command = command;
end

assign done = done_reg_1;
assign read_byte = read_byte_reg_1;
assign write_byte_reg = (direction)? write_byte : write_byte_reg;
endmodule