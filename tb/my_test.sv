// -----------------------------------------------------------------------------
// File: my_test.sv
// Author: baoqinghao
// Date: 2026-01-11
// Description: Main UVM Test. Starts the sequence and manages drain time.
// -----------------------------------------------------------------------------
`ifndef MY_TEST_SV
`define MY_TEST_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "my_env.sv"
`include "my_sequence.sv"

class my_test extends uvm_test;
    `uvm_component_utils(my_test)
    
    my_env env;

    function new(string name, uvm_component parent); 
        super.new(name, parent); 
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = my_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        my_sequence seq;
        
        phase.raise_objection(this);
        
        seq = my_sequence::type_id::create("seq");
        seq.start(env.agt.sqr);
        
        // Drain time: wait for last transaction to clear the pipeline
        #1000;
        
        phase.drop_objection(this);
    endtask

endclass
`endif