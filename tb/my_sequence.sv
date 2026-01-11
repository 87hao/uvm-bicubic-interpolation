// -----------------------------------------------------------------------------
// File: my_sequence.sv
// Author: baoqinghao
// Date: 2026-01-11
// Description: UVM Sequence. Reads input vectors from text files.
// -----------------------------------------------------------------------------
`ifndef MY_SEQUENCE_SV
`define MY_SEQUENCE_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "img_transaction.sv"

class my_sequence extends uvm_sequence #(img_transaction);
    `uvm_object_utils(my_sequence)
    
    function new(string name = "my_sequence");
        super.new(name);
    endfunction

    task body();
        int fd_r, fd_g, fd_b, fd_wx, fd_wy, fd_gold;
        int code;
        
        // Temp buffers for file reading
        bit [127:0] tmp_r, tmp_g, tmp_b; 
        bit [47:0]  tmp_wx, tmp_wy;      
        bit [23:0]  tmp_gold;            

        // 1. Open all input files
        fd_r    = $fopen("../python/sim_data/input_patch_r.txt", "r");
        fd_g    = $fopen("../python/sim_data/input_patch_g.txt", "r");
        fd_b    = $fopen("../python/sim_data/input_patch_b.txt", "r");
        fd_wx   = $fopen("../python/sim_data/input_wx.txt", "r");
        fd_wy   = $fopen("../python/sim_data/input_wy.txt", "r");
        fd_gold = $fopen("../python/sim_data/golden_results.txt", "r");

        if(!fd_r || !fd_gold) 
            `uvm_fatal("SEQ", "Failed to open input files! Check path ../python/sim_data/")

        // 2. Loop until End of File
        while (!$feof(fd_r)) begin
            req = img_transaction::type_id::create("req");
            start_item(req);

            // Read Hex strings from files
            code = $fscanf(fd_r, "%h", tmp_r);
            if(code != 1) break; // Stop if read fails
            
            void'($fscanf(fd_g, "%h", tmp_g));
            void'($fscanf(fd_b, "%h", tmp_b));
            void'($fscanf(fd_wx, "%h", tmp_wx)); 
            void'($fscanf(fd_wy, "%h", tmp_wy));
            void'($fscanf(fd_gold, "%h", tmp_gold)); 

            // 3. Unpack logic: Convert flat bits to arrays
            // Note: File data is Big Endian (Char 0 is MSB)
            for(int i=0; i<16; i++) begin
                req.patch_r[i] = tmp_r[127 - i*8 -: 8]; 
                req.patch_g[i] = tmp_g[127 - i*8 -: 8];
                req.patch_b[i] = tmp_b[127 - i*8 -: 8];
            end

            // Unpack Weights (12-bit per char chunk in file, take lower 10 bits)
            for(int i=0; i<4; i++) begin
                req.wx[i] = tmp_wx[47 - i*12 -: 12] & 10'h3FF; 
                req.wy[i] = tmp_wy[47 - i*12 -: 12] & 10'h3FF;
            end

            // Unpack Expected Result (RRGGBB)
            req.exp_r = tmp_gold[23:16];
            req.exp_g = tmp_gold[15:8];
            req.exp_b = tmp_gold[7:0];

            finish_item(req);
        end

        // Close file handles
        $fclose(fd_r); $fclose(fd_g); $fclose(fd_b);
        $fclose(fd_wx); $fclose(fd_wy); $fclose(fd_gold);
    endtask

endclass
`endif