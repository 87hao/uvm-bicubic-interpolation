// -----------------------------------------------------------------------------
// File: my_agent.sv
// Author: baoqinghao
// Date: 2026-01-11
// -----------------------------------------------------------------------------
`ifndef MY_AGENT_SV
`define MY_AGENT_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "my_driver.sv"
`include "my_monitor.sv"

class my_agent extends uvm_agent;
    `uvm_component_utils(my_agent)
    
    my_driver   drv;
    my_monitor  mon;
    uvm_sequencer #(img_transaction) sqr;

    function new(string name, uvm_component parent); 
        super.new(name, parent); 
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        drv = my_driver::type_id::create("drv", this);
        mon = my_monitor::type_id::create("mon", this);
        sqr = uvm_sequencer#(img_transaction)::type_id::create("sqr", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass
`endif