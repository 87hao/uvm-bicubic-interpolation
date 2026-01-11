// -----------------------------------------------------------------------------
// File: my_driver.sv
// Author: baoqinghao
// Date: 2026-01-11
// Description: Driver to push transactions to DUT interface.
// -----------------------------------------------------------------------------
`ifndef MY_DRIVER_SV
`define MY_DRIVER_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "img_transaction.sv"

class my_driver extends uvm_driver #(img_transaction);
    `uvm_component_utils(my_driver)
    
    virtual my_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual my_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Interface 'vif' not found in Config DB")
    endfunction

    task run_phase(uvm_phase phase);
        // Init signals
        vif.patch_flat_r <= '0;
        vif.patch_flat_g <= '0;
        vif.patch_flat_b <= '0;
        vif.wx_flat <= '0;
        vif.wy_flat <= '0;
        vif.valid_in <= 0;
        
        // Wait for reset release
        while(vif.rst) @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(req);
            drive_pkt(req);
            seq_item_port.item_done();
        end
    endtask

    // Pipeline Drive Mode: 1 packet per cycle
    task drive_pkt(img_transaction tr);
        @(posedge vif.clk); 
        
        vif.valid_in <= 1;
        
        // Flatten inputs and drive
        for(int i=0; i<16; i++) begin
            vif.patch_flat_r[i*8 +: 8] = tr.patch_r[i];
            vif.patch_flat_g[i*8 +: 8] = tr.patch_g[i];
            vif.patch_flat_b[i*8 +: 8] = tr.patch_b[i];
        end
        
        for(int i=0; i<4; i++) begin
            vif.wx_flat[i*10 +: 10] = tr.wx[i];
            vif.wy_flat[i*10 +: 10] = tr.wy[i];
        end
        // No extra wait here to keep pipeline full
    endtask

endclass
`endif