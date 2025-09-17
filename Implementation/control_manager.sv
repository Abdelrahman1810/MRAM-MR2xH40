/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: control_manager.sv
//|
*/

import shared_pkg::*;
module control_manager (
    input  logic        SCK,
    input  logic        CS,
    input  logic        RST_n,
    input  logic        HOLD,
    input  logic        clk_x2,

    input  byte         read_byte,
    input  logic        valid,
    input  logic        done,
    input  byte         mem_read_data,
    input  command_e    command,
    input  byte         SR,

    output bit          SLEEP_MODE,
    output logic        direction, // 1=> read, 0=> write
    output byte         write_byte,
    output logic        mem_write_en,
    output logic        mem_read_en,
    output logic [23:0] mem_address
);

line_phase_e line_phase;
int          counter;
int          counter_x2;
logic        direction_reg;
byte         write_byte_reg;
logic        mem_write_en_reg;
logic        mem_read_en_reg;
logic [23:0] mem_address_reg_1;
logic        done_reg_1;

always @(posedge clk_x2 or negedge RST_n) begin
    if (~RST_n | CS | ~HOLD) begin
        counter    <= 0;
        counter_x2 <= 0;
    end else begin
        counter_x2 <= counter_x2 + 1;
        if (counter_x2%2 == 0) 
            counter <= counter + 1;
    end
end

always @(negedge SCK or negedge RST_n or posedge CS) begin
    if (~RST_n | CS) begin
        line_phase <= NO_OPERATION;
    end
    else begin
        case (command)
            no_operation: begin
                line_phase <= OPCODE;
            end
            write_status_register: begin
                line_phase <= IN_DATA;
            end
            read_status_register: begin
                line_phase <= OUT_DATA;
            end
            write_enable: begin
            end
            write_disable: begin
            end
            read_data: begin
                if (counter < 16)
                    line_phase <= ADDRESS_2;

                if (done & counter == 16)
                    line_phase <= ADDRESS_1;

                if (done & counter == 24)
                    line_phase <= ADDRESS_0;

                if (done & counter == 32)
                    line_phase <= OUT_DATA;
            end
            write_data: begin
                if (counter < 16)
                    line_phase <= ADDRESS_2;

                if (done & counter == 16)
                    line_phase <= ADDRESS_1;

                if (done & counter == 24)
                    line_phase <= ADDRESS_0;

                if (done & counter == 32)
                    line_phase <= IN_DATA;
            end
            enter_sleep: begin
                SLEEP_MODE <= 1;
            end
            exit_sleep: begin
                SLEEP_MODE <= 0;
            end
            interrupt_op: begin
                line_phase <= INVALID_OPERATION;
            end
            default: 
                line_phase <= NO_OPERATION;
        endcase
        
        if (SLEEP_MODE)
            if (!(command inside {exit_sleep, no_operation}))
                line_phase <= INVALID_OPERATION;
    end
end

always @(posedge clk_x2 or negedge RST_n) begin
    if (~RST_n | CS) begin
        reset();
    end else begin
        case (line_phase)
            NO_OPERATION: begin
            end
            OPCODE: begin
            end
            ADDRESS_2: begin
                mem_address_reg_1[23:16] <= read_byte;
            end
            ADDRESS_1: begin
                mem_address_reg_1[15:8]  <= read_byte;
            end
            ADDRESS_0: begin
                mem_address_reg_1[7:0]   <= read_byte;
            end
            IN_DATA: begin
                direction_reg <= 0;
                if (done) begin
                    if (command == write_status_register) 
                        mem_write_en_reg <= 0;
                    else 
                        mem_write_en_reg <= 1;
                end
                else 
                    mem_write_en_reg <= 0;
            end
            OUT_DATA: begin
                direction_reg <= 1;
                if (done_reg_1) begin
                    if (command == read_status_register) 
                        mem_read_en_reg <= 0;
                    else 
                        mem_read_en_reg <= 1;
                end else 
                    mem_read_en_reg <= 0;
            end 
            INVALID_OPERATION: begin
                // DO NOTHING
            end
        endcase
    end

    if ((mem_write_en | mem_read_en) & counter_x2%8 == 1) 
        mem_address_reg_1 <= mem_address_reg_1 + 1;

    done_reg_1 <= done;
end

assign mem_write_en = mem_write_en_reg;
assign mem_read_en  = mem_read_en_reg;
assign mem_address  = mem_address_reg_1;
assign write_byte   = (command == read_status_register)? SR : mem_read_data;
assign direction    = direction_reg;

function void reset();
    direction_reg       <= 0;
    write_byte_reg      <= 0;
    mem_write_en_reg    <= 0;
    mem_read_en_reg     <= 0;
    mem_address_reg_1   <= 0;
endfunction
endmodule