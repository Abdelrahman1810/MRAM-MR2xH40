/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: shared_pkg.sv
//|
*/

package shared_pkg;

    `ifndef DENSITY
        `define DENSITY 40
    `endif
    parameter DENSITY = `DENSITY;
    parameter ADDRESS_SIZE = (DENSITY == 256)? 15 :        // 256 Kb => 32  KB
                             (DENSITY == 512)? 16 :        // 512 Kb => 64  KB
                             (DENSITY == 10 )? 17 :        // 1   Mb => 128 KB
                             (DENSITY == 40 )? 19 : 1;     // 4   Mb => 512 KB
/*
for (DENSITY == 40 ) => 512 KB = 524288 Byte
524288 Byte * 0.25 = 131072
524288 Byte * 0.5  = 262144
lower   quarter: 0      => 131072-1 | 0        => 01_FF_FF
Seconed quarter: 131072 => 262144-1 | 02_00_00 => 03_FF_FF
Third   quarter: 262144 => 393216-1 | 04_00_00 => 05_FF_FF
Upper   quarter: 393216 => 524288-1 | 06_00_00 => 07_FF_FF
BP1 BP0  protected
 0   0   X
 0   1   $urandom_range(06_00_00, 07_FF_FF); 
 1   0   $urandom_range(04_00_00, 07_FF_FF); 
 1   1   $urandom_range(0, 07_FF_FF); 
*/
    typedef enum logic [7:0] {
        interrupt_op                = 8'hZZ, // WRSR
        no_operation                = 8'h00, // WRSR
        write_enable                = 8'h06, // WREN
        write_disable               = 8'h04, // WRDI
        read_status_register        = 8'h05, // RDSR
        write_status_register       = 8'h01, // WRSR
        read_data                   = 8'h03, // READ
        write_data                  = 8'h02, // WRITE
        enter_sleep                 = 8'hB9, // SLEEP
        exit_sleep                  = 8'hAB  // WAKE
    } command_e;

    typedef enum logic[2:0] {
        NO_OPERATION,
        OPCODE,
        ADDRESS_2,
        ADDRESS_1,
        ADDRESS_0,
        IN_DATA,
        OUT_DATA,
        INVALID_OPERATION
    } line_phase_e;

    typedef enum logic[1:0] {
        CS_HIGH,
        COMMAND,
        ONE_BYTE
    } state_e;

    command_e status_register_cmd [] = {
        write_enable,
        write_disable,
        read_status_register,
        write_status_register
    };

endpackage