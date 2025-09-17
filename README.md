# Implementation and Verification using UVM for MRAM MR2xH40
## Description
MR2xH40 is a  family of 4,194,304-bit magnetoresistive random access memory (MRAM) devices 
organized as 524,288 words of 8 bits.  They are the ideal memory solution for applications that must store and retrieve data and programs quickly using a small number of I/O pins.  They have serial EEPROM and serial Flash compatible read/write timing with no write delays and unlimited read/write endurance.  Unlike other serial memories, with the MR2xH40 family both reads and writes can occur randomly in memory with no delay between writes. 

## run
1. No GUI run
    ```
    vsim -c -do "crun.tcl"
    ```
2. GUI run
    ```
    vsim -do "run.tcl"
    ```

## TODO
1. UVM environment for the device
2. Makefile
3. regression test script
4. extract pattern for emulation