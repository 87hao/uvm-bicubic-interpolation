// -----------------------------------------------------------------------------
// File: top_tb.sv
// Author: baoqinghao
// Date: 2026-01-11
// Description: Top-level Testbench. Instantiates DUT and UVM Interface.
// -----------------------------------------------------------------------------
`timescale 1ns/1ns

// 1. Include UVM Macros and Package
`include "uvm_macros.svh"
import uvm_pkg::*;

// 2. Include all testbench components
// (Assuming all files are in the same directory)
`include "img_transaction.sv"
`include "my_sequence.sv"
`include "my_if.sv"
`include "my_driver.sv"
`include "my_monitor.sv"
`include "my_agent.sv"
`include "my_scoreboard.sv"
`include "my_env.sv"
`include "my_test.sv"

module top_tb;
    reg clk;
    reg rst;

    // --- Clock Generation (100MHz) ---
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // --- Reset Generation ---
    initial begin
        rst = 1;
        #20 rst = 0;
    end

    // --- Interface Instantiation ---
    my_if intf(clk, rst);

    // --- DUT Instantiation ---
    top_color dut (
        .clk(clk),
        .rst(rst),
        .patch_flat_r(intf.patch_flat_r),
        .patch_flat_g(intf.patch_flat_g),
        .patch_flat_b(intf.patch_flat_b),
        .wx_flat(intf.wx_flat),
        .wy_flat(intf.wy_flat),
        .pixel_out_r(intf.pixel_out_r),
        .pixel_out_g(intf.pixel_out_g),
        .pixel_out_b(intf.pixel_out_b)
    );

    // --- Start UVM Test ---
    initial begin
        // Set interface in Config DB
        uvm_config_db#(virtual my_if)::set(null, "*", "vif", intf);
        
        `uvm_info("TOP", "Starting Simulation...", UVM_LOW)
        
        // Run the test named "my_test"
        run_test("my_test");
    end
    
    // --- Watchdog Timer ---
    initial begin
        #10000000; // Timeout limit
        `uvm_fatal("TOP", "Simulation Timeout! Possible deadlock.")
    end

endmodule