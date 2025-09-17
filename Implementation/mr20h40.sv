/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: mr20h40.sv
//|
*/

import shared_pkg::*;

module mr20h40 (
    input   logic SCK,
    input   logic CS,
    input   logic RST_n,
    input   logic clk_x2,
    input   logic SI,
    output  logic SO,
    input   logic WP,
    input   logic HOLD
);

logic           direction;
byte            write_byte;
command_e       command;
byte            read_byte;
logic           done;
byte            mem_read_data;
logic           mem_write_en;
logic           mem_read_en;
logic [23:0]    mem_address;
logic           ref_clk;
logic           WEL, BP0, BP1;
byte            SR;
logic           valid;
logic           SLEEP_MODE;

serial_interface spi_interface (
    /*input   logic     */  .SCK(SCK),
    /*input   logic     */  .CS(CS),
    /*input   logic     */  .RST_n(RST_n),
    /*input   logic     */  .clk_x2(clk_x2),
    /*input   logic     */  .HOLD(HOLD),
    /*input   logic     */  .SI(SI),
    /*output  logic     */  .SO(SO),
    
    /*input   logic     */  .direction(direction),
    /*input   byte      */  .write_byte(write_byte),
    /*output  command_e */  .command(command),
    /*output  byte      */  .read_byte(read_byte),
    /*output  logic     */  .done(done)
);

status_register_manager sr_mngr(
    /*input logic     */    .SCK(SCK),
    /*input logic     */    .CS(CS),
    /*input logic     */    .RST_n(RST_n),
    /*input logic     */    .clk_x2(clk_x2),
    /*input logic     */    .WP(WP),
    /*input logic     */    .HOLD(HOLD),
    /*input logic     */    .done(done),
    /*input logic     */    .SLEEP_MODE(SLEEP_MODE),
    /*input command_e */    .command(command),
    /*input byte      */    .read_byte(read_byte),
    /*output logic    */    .WEL(WEL),
    /*output byte     */    .SR(SR),
    /*output logic    */    .BP0(BP0),
    /*output logic    */    .BP1(BP1) 
);

control_manager ctrl_mngr (
    /*input   logic*/       .SCK(SCK),
    /*input   logic*/       .CS(CS),
    /*input   logic*/       .RST_n(RST_n),
    /*input   logic*/       .HOLD(HOLD),    
    /*input   logic*/       .clk_x2(clk_x2),

    /*input  byte*/         .mem_read_data(mem_read_data),
    /*input  command_e*/    .command(command),
    /*input  byte*/         .SR(SR),
    /*input  byte*/         .read_byte(read_byte),
    /*input  logic*/        .done(done),

    /*output  logic*/       .SLEEP_MODE(SLEEP_MODE),
    /*output logic*/        .direction(direction), // 1=> read, 0=> write
    /*output byte*/         .write_byte(write_byte),
    /*output logic*/        .mem_write_en(mem_write_en),
    /*output logic*/        .mem_read_en(mem_read_en),
    /*output logic [23:0]*/ .mem_address(mem_address),
    /*output logic*/        .valid(valid)
);

memory_array mem_Array_i(
    /*input logic*/         .clk(ref_clk),
    /*input logic*/         .rst_n(RST_n),
    /*output byte*/         .mem_read_data(mem_read_data),
    /*input logic*/         .wr_en(mem_write_en),
    /*input logic*/         .rd_en(mem_read_en),
    /*input byte*/          .mem_write_data(read_byte),
    /*input logic [23:0]*/  .mem_address(mem_address),
    /*input logic*/         .BP0(BP0),
    /*input logic*/         .BP1(BP1),
    /*output logic*/        .valid(valid)
);

clk_generator clk_gen (
    /*input logic*/         .RST_n(RST_n),
    /*input logic*/         .clk_x2(clk_x2),
    /*output logic*/        .ref_clk(ref_clk)
);
endmodule