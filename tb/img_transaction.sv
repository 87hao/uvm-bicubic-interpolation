// -----------------------------------------------------------------------------
// File: img_transaction.sv
// Author: baoqinghao
// Date: 2026-01-11
// Description: UVM Sequence Item for image pixel data and weights.
// -----------------------------------------------------------------------------
`ifndef IMG_TRANSACTION_SV
`define IMG_TRANSACTION_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class img_transaction extends uvm_sequence_item;

    // --- Randomize Inputs ---
    rand bit [7:0] patch_r [15:0]; // 4x4 Patch Red
    rand bit [7:0] patch_g [15:0]; // 4x4 Patch Green
    rand bit [7:0] patch_b [15:0]; // 4x4 Patch Blue
    rand bit [9:0] wx [3:0];       // Bicubic weights X
    rand bit [9:0] wy [3:0];       // Bicubic weights Y

    // --- Expected Output (for Scoreboard) ---
    bit [7:0] exp_r;
    bit [7:0] exp_g;
    bit [7:0] exp_b;
    
    // --- Actual Output (from Monitor) ---
    bit [7:0] act_r;
    bit [7:0] act_g;
    bit [7:0] act_b;

    `uvm_object_utils_begin(img_transaction)
        `uvm_field_sarray_int(patch_r, UVM_ALL_ON)
        `uvm_field_sarray_int(patch_g, UVM_ALL_ON)
        `uvm_field_sarray_int(patch_b, UVM_ALL_ON)
        `uvm_field_sarray_int(wx, UVM_ALL_ON)
        `uvm_field_sarray_int(wy, UVM_ALL_ON)
        `uvm_field_int(exp_r, UVM_ALL_ON)
        `uvm_field_int(exp_g, UVM_ALL_ON)
        `uvm_field_int(exp_b, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "img_transaction");
        super.new(name);
    endfunction

endclass
`endif