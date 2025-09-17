/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: testbench.sv
//| Description: testbench for one core of MR20H40
//| 
*/

`timescale 1ns/1ps
import shared_pkg::*;
`define R0      0
`define WEL     1
`define BP0     2
`define BP1     3
`define R1      4
`define R2      5
`define R3      6
`define SRWD    7

module testbench;
    /*input*/   logic SCK;
    /*input*/   logic CS;
    /*input*/   logic RST_n;
    /*input*/   logic clk_x2;
    /*input*/   logic SI;
    /*output*/  logic SO;
    /*input*/   logic WP;
    /*input*/   logic HOLD;

mr20h40 mram(
    .SCK(SCK),
    .CS(CS),
    .RST_n(RST_n),
    .clk_x2(clk_x2),
    .SI(SI),
    .SO(SO),
    .WP(WP),
    .HOLD(HOLD)
);


parameter SCK_HALF_PERIOD   = 2;
parameter CLK2X_HALF_PERIOD = 1;
logic ref_clk;
logic SCK_en;

// External device driver for SI (when DUT is reading)
logic SI_en;
logic SI_val;

assign SI   = SI_en   ? SI_val   : 1'bz;
assign SCK = (SCK_en)? ref_clk : 0;


//|
//| refrence clk generator
//|
initial begin
    ref_clk = 0;
    forever begin
        #(SCK_HALF_PERIOD) ref_clk = ~ref_clk;
    end
end

//|
//| clk_x2 generator
//|
initial begin
    clk_x2 = 0;
    #(SCK_HALF_PERIOD-CLK2X_HALF_PERIOD);
    forever begin
        #(CLK2X_HALF_PERIOD) clk_x2 = ~clk_x2;
    end
end

int          error_cnt = 0;
byte         test_in;
byte         test_out;
logic        SLEEP_MODE;
logic [23:0] address_in;
reg [7:0]    Goldem_mem_Array_i [0:(2**ADDRESS_SIZE)-1];
byte         golden_SR;
logic        WEL, BP0, BP1, SRWD;

assign WEL  = golden_SR[`WEL];
assign BP0  = golden_SR[`BP0];
assign BP1  = golden_SR[`BP1];
assign SRWD = golden_SR[`SRWD];

//|
//| Preloading
//|
initial begin
    $readmemh("memory_preload.dat", mram.mem_Array_i.mem_Array_i);
    $readmemh("memory_preload.dat", Goldem_mem_Array_i);
end

//|
//| Serial in (SO), Parallel out (check_read_byte) for checking
//|
byte check_read_byte;
SIPO SO_checker(
    /*input  logic       */.clk(ref_clk),
    /*input  logic       */.rst_n(RST_n),
    /*input  logic       */.shift_en(SO!==1'bZ),
    /*input  logic       */.serial_in(SO),
    /*output logic [7:0] */.parallel_out(check_read_byte)
);

initial begin
//| 
//| reset 
//| 
reset();

/*
BP1 BP0  protected
 0   0   X
 0   1   $urandom_range(24'h06_00_00, 24'h07_FF_FF); 
 1   0   $urandom_range(24'h04_00_00, 24'h07_FF_FF); 
 1   1   $urandom_range(0, 24'h07_FF_FF); 
*/

repeat(2) begin
test();
end


#300;
check_mem_content();
check_errors(error_cnt);
$finish;
end

task automatic test();
    randcase
    1'b1: begin
    $display("Write Disable");
    //| 
    //| Write Disable
    //| 
        write_enable_disable(0);
        write_status_register(8'hff);
        read_status_register(test_out);
    end
    1'b1: begin
    $display("Access SR");
    //| 
    //| Access SR
    //| 
        repeat(10)begin
            test_in = $urandom;
            case ($urandom_range(0, 7))
                3'b000: begin
                    test_in[`SRWD] = 0;
                    write_enable_disable(0);
                    WP = 0;
                end 
                3'b001: begin
                    test_in[`SRWD] = 0;
                    write_enable_disable(0);
                    WP = 1;
                end 
                3'b010: begin
                    test_in[`SRWD] = 0;
                    write_enable_disable(1);
                    WP = 0;
                end 
                3'b011: begin
                    test_in[`SRWD] = 0;
                    write_enable_disable(1);
                    WP = 1;
                end 
                3'b100: begin
                    test_in[`SRWD] = 1;
                    write_enable_disable(0);
                    WP = 0;
                end 
                3'b101: begin
                    test_in[`SRWD] = 1;
                    write_enable_disable(0);
                    WP = 1;
                end 
                3'b110: begin
                    test_in[`SRWD] = 1;
                    write_enable_disable(1);
                    WP = 0;
                end 
                3'b111: begin
                    test_in[`SRWD] = 1;
                    write_enable_disable(1);
                    WP = 1;
                end 
            endcase
            write_status_register(test_in);
            read_status_register(test_out);
        end
    end
    1'b1: begin
    $display("Write Data All memory");
    //| 
    //| Write Data All memory
    //| 
        write_enable_disable(1);
        test_in = $urandom;
        write_data(24'h00_00_00, test_in, 24'h07_FF_FF);
        read_data(24'h00_00_00, test_out, $urandom_range(24'h00_00_FF, 24'h07_FF_FF));
    end
    1'b1: begin
    $display("Write with Protect the Upper Quarter");
    //| 
    //| Write with Protect the Upper Quarter
    //| Test {BP1, BP0} = 2'b01
    //| 
        write_enable_disable(1); WP = 0;
        test_in = 8'b0000_0100;
        write_status_register(test_in); 
        read_status_register(test_out);

        repeat(5) begin
            test_in = $urandom;
            address_in = $urandom_range(24'h06_00_00, 24'h07_FF_FF);
            write_data(address_in, test_in, $urandom_range(5, 30));
            read_data(address_in, test_out, $urandom_range(5, 30));
        end
    end
    1'b1: begin
    $display("Write with Protect the Upper Half");
    //| 
    //| Write with Protect the Upper Half
    //| Test {BP1, BP0} = 2'b10
    //| 
        write_enable_disable(1); WP = 1;
        test_in = 8'b0000_1000;
        write_status_register(test_in); 
        read_status_register(test_out);

        repeat(5) begin
            test_in = $urandom;
            address_in = $urandom_range(24'h04_00_00, 24'h07_FF_FF);
            write_data(address_in, test_in, $urandom_range(5, 30));
            read_data(address_in, test_out, $urandom_range(5, 30));
        end
    end
    1'b1: begin
    $display("Write with Protect All Memory");
    //| 
    //| Write with Protect All Memory
    //| Test {BP1, BP0} = 2'b11
    //| 
        write_enable_disable(1); WP = 1;
        test_in = 8'b0000_1100;
        write_status_register(test_in); 
        read_status_register(test_out);

        repeat(5) begin
            test_in = $urandom;
            address_in = $urandom_range(0, 24'h07_FF_FF);
            write_data(address_in, test_in, $urandom_range(5, 30));
            read_data(address_in, test_out, $urandom_range(5, 30));
        end
    end
    1'b1: begin
    $display("Read Data then Read SR");
    //| 
    //| Read Data then Read SR
    //| 
        repeat(5) begin
            read_data(24'h04_00_00, test_out, $urandom_range(100, 300));
            read_status_register(test_out);
        end
    end
    1'b1: begin
    $display("Sleep & Wake");
    //| 
    //| Sleep & Wake
    //| 
        sleep_wake(1);
            write_data(24'h00_00_00, 8'hee, 1);
            read_data(24'h04_00_00, test_out, 1);
            write_enable_disable(1); WP = 1;
            write_status_register(8'hff);
            read_status_register(test_out);
        sleep_wake(0);
    end
    1'b1: begin
    $display("Interrupt");
    //| 
    //| Interrupt
    //| 
        fork
            begin
                write_data(24'h00_AA_00, 8'h65, 1);
                HOLD = 1;
            end
            begin
                repeat($urandom_range(1, 39)) @(posedge ref_clk);
                HOLD = 0;
            end
        join

        fork
            begin
                read_data(24'h04_00_00, test_out, 1);
                HOLD = 1;
            end
            begin
                repeat($urandom_range(1, 39)) @(posedge ref_clk);
                HOLD = 0;
            end
        join

        fork
            begin
                write_enable_disable(0); WP = 1;
                HOLD = 1;
            end
            begin
                repeat($urandom_range(1, 7)) @(posedge ref_clk);
                HOLD = 0;
            end
        join

        fork
            begin
                write_status_register(8'h00); WP = 1;
                HOLD = 1;
            end
            begin
                repeat($urandom_range(1, 7)) @(posedge ref_clk);
                HOLD = 0;
            end
        join
    end
    endcase
endtask

task automatic reset();
    SLEEP_MODE = 0;
    CS = 1;
    SCK_en = 0;
    SI_en = 0;
    RST_n=0;
    WP   = 1'b1;
    HOLD = 1'b1;
    repeat(8) @(posedge ref_clk);
    RST_n=1;
endtask

task automatic start_transaction();
    CS = 0;
    @(negedge ref_clk);
    SCK_en = 1;    
endtask

task automatic end_transaction();
    SCK_en = 0;
    @(negedge ref_clk);
    CS = 1;
    repeat(8) @(posedge ref_clk);
    CS = 0;
endtask

task automatic write_enable_disable(bit en = 1);
    bit interrupt = 0;
    fork : my_fork_block
        begin
            start_transaction();
            if (en) value_SI(8'h06);
            else    value_SI(8'h04);
            end_transaction();
        end
        begin
            forever begin
                if (HOLD == 0) 
                    interrupt = 1;
                @(posedge ref_clk);
            end
        end
    join_any

    disable my_fork_block;

    if ((interrupt|SLEEP_MODE)==0)
        golden_SR[`WEL] = en;
endtask

task automatic sleep_wake(bit sleep = 1);
    start_transaction();
    if (sleep) value_SI(8'hB9); // enter_sleep // SLEEP
    else       value_SI(8'hAB); // exit_sleep // WAKE
    end_transaction();
    SLEEP_MODE = sleep;
endtask

task automatic write_data(input logic [23:0] address, input byte wr_data, int number_of_bytes = 1);
    byte data = wr_data;
    bit interrupt = 0;
    fork : my_fork_block
        begin
            start_transaction();
            value_SI(8'h02);
            value_SI(address[23:16]);
            value_SI(address[15:8]);
            value_SI(address[7:0]);

            repeat(number_of_bytes) begin 
                value_SI(data);
                data=data+1;
            end

            end_transaction();
        end
        begin 
            forever begin
                if (HOLD == 0) 
                    interrupt = 1;
                @(posedge ref_clk);
            end
        end
    join_any

    disable my_fork_block;

    if ((interrupt|SLEEP_MODE)==0)
        write_golden_mem(address, wr_data, number_of_bytes);
endtask

task automatic read_data(input logic [23:0] address, output byte rd_data, input int number_of_bytes = 1);
    logic [23:0] address_ = address;
    start_transaction();
    value_SI(8'h03);
    value_SI(address[23:16]);
    value_SI(address[15:8]);
    value_SI(address[7:0]);
    repeat(number_of_bytes) begin
        fork
            begin
                value_SO();
            end
            begin
                repeat(8) @(negedge ref_clk);
                rd_data = check_read_byte;
                fork
                begin
                    @(negedge ref_clk);
                    if (HOLD & !SLEEP_MODE) begin
                        if (check_read_byte != Goldem_mem_Array_i[address_]) begin
                            error_cnt++;
                            $error("Memory-Mismatch: actual = %2h, exp = %2h, addr = 24'h%6h", check_read_byte, Goldem_mem_Array_i[address_], address_);
                        end
                    end
                    address_ = address_ + 1;
                end    
                join_none
            end
        join_any
    end
    end_transaction();
endtask

task automatic write_status_register(input byte data);
    bit interrupt = 0;
    fork : my_fork_block
        begin
            start_transaction();
            value_SI(8'h01);
            value_SI(data);
            end_transaction();
        end
        begin
            forever begin
                if (HOLD == 0) 
                    interrupt = 1;
                @(posedge ref_clk);
            end
        end
    join_any

    disable my_fork_block;

    if ((interrupt|SLEEP_MODE)==0)
        write_golden_SR(data);
endtask

task automatic read_status_register(output byte rd_data);
    start_transaction();
    value_SI(8'h05);
    fork
        begin
            value_SO();
        end
            begin
                repeat(8) @(negedge ref_clk);
                rd_data = check_read_byte;
                fork
                begin
                    @(negedge ref_clk);
                    if (HOLD & !SLEEP_MODE) begin
                        if (check_read_byte != golden_SR) begin
                            error_cnt++;
                            $error("SR-Mismatch: actual = %2h, exp = %2h", check_read_byte, golden_SR);
                        end
                    end
                end    
                join_none
            end
    join_any

    end_transaction();
endtask

task automatic value_SI(input byte SI_);
    enabled_SIO_spi(1);
    for (int i = 7; i >= 0; i--) begin
        SI_val   = SI_[i];
        @(negedge SCK);
    end 
    enabled_SIO_spi(0);
endtask

task automatic value_SO();
    enabled_SIO_spi(0);
    for (int i = 7; i >= 0; i--) begin
        @(negedge SCK);
    end 
endtask

task automatic enabled_SIO_spi(bit enable = 1);
    SI_en    = enable   ;
endtask

function automatic bit mem_protected_area(input logic [23:0] address);
    /*
    lower   quarter: 0      => 131072-1 | 0        => 01_FF_FF
    Seconed quarter: 131072 => 262144-1 | 02_00_00 => 03_FF_FF
    Third   quarter: 262144 => 393216-1 | 04_00_00 => 05_FF_FF
    Upper   quarter: 393216 => 524288-1 | 06_00_00 => 07_FF_FF
    */
    logic [23:0] start_protected_address;

    case ({BP1, BP0})
        2'b00: begin
            return 0;
        end 
        2'b01: begin
            start_protected_address = 24'h06_00_00;
            if (address < start_protected_address)
                return 0;
            else 
                return 1;
        end 
        2'b10: begin
            start_protected_address = 24'h04_00_00;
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

function automatic bit Is_SR_Protected();
    if (WEL == 0)        return 1;
    if (SRWD==1 & WP==0) return 1;
    return 0;
endfunction

function automatic void check_mem_content();
    int error_counter = 0;
    foreach (mram.mem_Array_i.mem_Array_i[i]) begin

        if (mram.mem_Array_i.mem_Array_i[i] !== Goldem_mem_Array_i[i]) begin
            $error("mram.mem_Array_i.mem_Array_i[i] = %2h, Goldem_mem_Array_i[i] = %2h", mram.mem_Array_i.mem_Array_i[i], Goldem_mem_Array_i[i]);
            $error("mem_address = 6'd%0d, 6'h%6h", i,i);
            error_cnt++;
            // return 0;
        end 
        if (mram.mem_Array_i.mem_Array_i[i] === 8'hXX) begin
            $error("mram.mem_Array_i.mem_Array_i has X value");
            error_cnt++;
            // return 0;
        end
        if (Goldem_mem_Array_i[i] === 8'hXX) begin
            $error("Goldem_mem_Array_i has X value");
            error_cnt++;
            // return 0;
        end
    end
    
endfunction

function automatic void write_golden_SR(byte SR_);
    // $display("%0t: WEL = %0d, SRWD = %0d, WP = %0d",$time, golden_SR[`WEL], golden_SR[`SRWD], WP);
    // $display("%0t: SR_ = %2h",$time, SR_);
    // $display("%0t: Is_SR_Protected = %0d",$time, Is_SR_Protected(golden_SR[`WEL], golden_SR[`SRWD], WP));
    if (Is_SR_Protected() == 0) begin
        golden_SR[`SRWD] = SR_[`SRWD];    
        golden_SR[`BP0]  = SR_[`BP0] ;
        golden_SR[`BP1]  = SR_[`BP1] ;
    end
endfunction

function automatic void write_golden_mem(input logic [23:0] address, input byte data, input int num_of_writes);
    repeat(num_of_writes) begin
        if (mem_protected_area(address) == 0) 
            Goldem_mem_Array_i[address[ADDRESS_SIZE-1:0]] = data;
        
        address = address + 1;
        data    = data + 1;
        if (address > 24'h07_FF_FF) return;
    end
endfunction

function void check_errors(int cnt);
    if (cnt > 0) begin
        $write("************************************************************************\n");
        $write("************************************************************************\n");
        $write("**************************** Test Faild :( *****************************\n");
        $write("************************** check_errors = %0d ***************************\n", cnt);
        $write("************************************************************************\n");
    end else begin
        $write("************************************************************************\n");
        $write("************************************************************************\n");
        $write("**************************** Test Passed :) ****************************\n");
        $write("************************************************************************\n");
        $write("************************************************************************\n");
    end
        $display;
endfunction
endmodule