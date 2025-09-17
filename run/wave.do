onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -color white /testbench/ref_clk
add wave -noupdate -expand -group TB /testbench/SCK
add wave -noupdate -expand -group TB /testbench/CS
add wave -noupdate -expand -group TB /testbench/RST_n
add wave -noupdate -expand -group TB /testbench/clk_x2
add wave -noupdate -expand -group TB /testbench/SI
add wave -noupdate -expand -group TB /testbench/SO
add wave -noupdate -expand -group TB /testbench/WP
add wave -noupdate -expand -group TB -color gold /testbench/HOLD
add wave -noupdate -expand -group DUT /testbench/mram/SCK
add wave -noupdate -expand -group DUT /testbench/mram/CS
add wave -noupdate -expand -group DUT /testbench/mram/RST_n
add wave -noupdate -expand -group DUT /testbench/mram/clk_x2
add wave -noupdate -expand -group DUT /testbench/mram/SI
add wave -noupdate -expand -group DUT /testbench/mram/SO
add wave -noupdate -expand -group DUT /testbench/mram/WP
add wave -noupdate -expand -group DUT /testbench/mram/HOLD
add wave -noupdate -group MEM /testbench/mram/mem_Array_i/mem_Array_i
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 4} {8764 ns} 1} {{Cursor 2} {3508 ns} 0}
quietly wave cursor active 2
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ns} {123352814 ns}
