//RV32I Processor Test Bench
//Inputs:
//  None 
//Outputs:
//  Register values (x0 - x31) [31:0], printed to the terminal and results.txt
//  Memory words at 0x0, 0x4, 0x8 [31:0], printed to the terminal and results.txt
//  Waveform file 

// Notes:
// Make a file of all of the input instructions we will need
// Make a file for what the output should be
// Once the test bench finishes, write a python script that compares the two files line by line

// Functionality:
// Instances the top module of the processor
// Top will read from the file and parse the instructions
// The test bench will record what the processor does
// A file will be outputted with the results
// We will manually review the output file to make sure instructions were followed correctly

`timescale 10ns/10ns 
`include "top.sv" 

module riscv_tb; 

    logic clk = 0; 
    logic RGB_R, RGB_G, RGB_B; // Unused but defined in top

    integer cycle; // Loop counter for the number of clock cycles we have waited
    integer r; // Register number currently being checked (0 - 31)
    integer addr; // Address that should have a value based on the instruction set
    integer out_file; // Output text file containing memory address and present value
    logic [31:0] word; // Memory word located at a given address

    top u0 ( 
        .clk            (clk), 
        .RGB_R          (RGB_R), 
        .RGB_G          (RGB_G), 
        .RGB_B          (RGB_B) 
    ); 

    // Logic flow:
    // 1. Run the processor until it reaches the final loop
    // 2. Wait a few cycles so the last writes finish
    // 3. Print every register and the memory words we care about
    // 4. Close the file and end the simulation

    initial begin 
        $dumpfile("riscv.vcd"); // Name of the waveform file to write
        $dumpvars(0, riscv_tb); // Record every signal in the test bench and everything below it

        // Run until the PC reaches the final loop, or time out after 25000 cycles
        // !== is used so an unknown (X) PC at startup doesn't end the loop early.
        for (cycle = 0; cycle < 25000 && u0.PC !== 32'h000010BC; cycle = cycle + 1) begin // Keep going until limit and not at the final loop address
            @(posedge clk); // Wait one clock cycle before checking again
        end

        // Let the last writes finish
        for (cycle = 0; cycle < 10; cycle = cycle + 1) begin // Wait 10 more cycles
            @(posedge clk); // Wait one clock cycle
        end
 
        out_file = $fopen("results.txt", "w"); // Open the results.txt file in write mode 

        for (r = 0; r < 32; r = r + 1) begin // Go through all 32 registers, x0 to x31
            $display("x%0d = 0x%08h", r, u0.rf[r]); // Print the register number and its value in hex to the terminal
            $fdisplay(out_file, "x%0d = 0x%08h", r, u0.rf[r]); // Write the same line to results.txt
        end 

        // Check memory words at 0x0, 0x4, 0x8
        // This is seperate from the other parts and only looks at test instructions lines 36-38
        for (addr = 0; addr <= 8; addr = addr + 4) begin // Move four bytes forward each time, one word per loop
            word = {u0.u_memory.dmem3.memory[addr / 4], // Byte 3 (bits 31:24), divide by 4 since each memory holds one byte per word
                    u0.u_memory.dmem2.memory[addr / 4], // Byte 2 (bits 23:16)
                    u0.u_memory.dmem1.memory[addr / 4], // Byte 1 (bits 15:8)
                    u0.u_memory.dmem0.memory[addr / 4]}; // Byte 0 (bits 7:0), stuck together into one 32 bit word
            $display("mem[0x%08h] = 0x%08h", addr, word); // Print the address and the word in hex to the terminal
            $fdisplay(out_file, "mem[0x%08h] = 0x%08h", addr, word); // Write the same line to results.txt
        end 

        $fclose(out_file); // Close results.txt so everything gets saved
        $finish; // End the simulation
    end 

    always begin 
        #4 
        clk = ~clk; 
    end 

endmodule 
