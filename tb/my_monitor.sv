// -----------------------------------------------------------------------------
// File: my_monitor.sv
// Author: baoqinghao
// Date: 2026-01-11
// Description: Monitors DUT output and dumps to text files.
// -----------------------------------------------------------------------------
`ifndef MY_MONITOR_SV
`define MY_MONITOR_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "img_transaction.sv"

class my_monitor extends uvm_monitor;
    `uvm_component_utils(my_monitor)
    
    virtual my_if vif;
    uvm_analysis_port #(img_transaction) ap;
    
    // File handles
    int f_out_r, f_out_g, f_out_b;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual my_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Interface 'vif' not found")
            
        // Open files for Python post-processing
        f_out_r = $fopen("../python/sim_data/output_r.txt", "w");
        f_out_g = $fopen("../python/sim_data/output_g.txt", "w");
        f_out_b = $fopen("../python/sim_data/output_b.txt", "w");
        
        if (!f_out_r || !f_out_g || !f_out_b) 
            `uvm_error("MON", "Failed to open output files in ../python/sim_data/")
    endfunction

    task run_phase(uvm_phase phase);
        img_transaction tr;
        forever begin
            @(posedge vif.clk);
            
            // Capture valid data when not in reset
            if(vif.rst == 0) begin 
                tr = img_transaction::type_id::create("tr");
                
                // 1. Sample DUT output (Lower 8 bits)
                tr.act_r = vif.pixel_out_r[7:0]; 
                tr.act_g = vif.pixel_out_g[7:0];
                tr.act_b = vif.pixel_out_b[7:0];
                
                // 2. Dump to file (Hex format)
                $fdisplay(f_out_r, "%02h", tr.act_r);
                $fdisplay(f_out_g, "%02h", tr.act_g);
                $fdisplay(f_out_b, "%02h", tr.act_b);

                // 3. Send to Scoreboard
                ap.write(tr);
            end
        end
    endtask
    
    function void final_phase(uvm_phase phase);
        if (f_out_r) $fclose(f_out_r); 
        if (f_out_g) $fclose(f_out_g); 
        if (f_out_b) $fclose(f_out_b);
    endfunction

endclass
`endif