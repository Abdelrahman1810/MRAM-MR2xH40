/*
//|
//| Author: Abdelrahman Mohamed Ali
//| Project: MRAM MR2xH40
//| Date: Septemper 17, 2025
//| File Name: mr20h40.sv
//|
*/

module mram (
    input   wire SCK,
    input   wire CS_0,
    input   wire CS_1,
    input   wire RST_n,
    input   wire clk_x2,

    input   wire SI,
    output  wire SO,
    input   wire WP,
    input   wire HOLD_0,
    input   wire HOLD_1
);
    
mr20h40 mr20h40_core_0 (
    /*input   logic*/ .SCK(SCK),
    /*input   logic*/ .CS(CS_0),
    /*input   logic*/ .RST_n(RST_n),
    /*input   logic*/ .clk_x2(clk_x2),

    /*input   logic*/ .SI(SI),
    /*output  logic*/ .SO(SO),
    /*input   logic*/ .WP(WP_0),
    /*input   logic*/ .HOLD(HOLD_0)
);
    
mr20h40 mr20h40_core_1 (
    /*input   logic*/ .SCK(SCK),
    /*input   logic*/ .CS(CS_1),
    /*input   logic*/ .RST_n(RST_n),
    /*input   logic*/ .clk_x2(clk_x2),

    /*input   logic*/ .SI(SI),
    /*output  logic*/ .SO(SO),
    /*input   logic*/ .WP(WP),
    /*input   logic*/ .HOLD(HOLD_1)
);

endmodule