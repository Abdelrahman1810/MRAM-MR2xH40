vlog -f src_files.f
vsim -c -voptargs=+acc work.testbench -sv_seed random -classdebug

do wave.do

run -all