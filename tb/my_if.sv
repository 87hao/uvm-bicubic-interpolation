// -----------------------------------------------------------------------------
// File: my_if.sv
// Author: baoqinghao
// Date: 2026-01-11
// Description: Interface connecting Testbench and DUT.
// -----------------------------------------------------------------------------
`ifndef MY_IF_SV
`define MY_IF_SV

interface my_if(input clk, input rst);
    
    // DUT Inputs (Flattened)
    logic [127:0] patch_flat_r;
    logic [127:0] patch_flat_g;
    logic [127:0] patch_flat_b;
    logic [39:0]  wx_flat;
    logic [39:0]  wy_flat;
    
    // DUT Outputs
    logic [15:0] pixel_out_r;
    logic [15:0] pixel_out_g;
    logic [15:0] pixel_out_b;
    
    // Control
    logic valid_in;

endinterface
`endif