// -----------------------------------------------------------------------------
// File: my_env.sv
// Author: baoqinghao
// Date: 2026-01-11
// -----------------------------------------------------------------------------
`ifndef MY_ENV_SV
`define MY_ENV_SV

import uvm_pkg::*;
`include "uvm_macros.svh"
`include "my_agent.sv"
`include "my_scoreboard.sv"

class my_env extends uvm_env;
    `uvm_component_utils(my_env)
    
    my_agent agt;
    my_scoreboard scb;

    function new(string name, uvm_component parent); 
        super.new(name, parent); 
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = my_agent::type_id::create("agt", this);
        scb = my_scoreboard::type_id::create("scb", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        // Connect Monitor Output to Scoreboard Input
        agt.mon.ap.connect(scb.imp);
    endfunction

endclass
`endif