// =============================================================================
// File Name   : top_color.v
// Module Name : top_color
// Author      : baoqinghao
// Date        : 2026-01-11
// Description : Top-level module for RGB Bicubic Interpolation.
//               Instantiates three independent interpolators for R, G, and B.
// =============================================================================

`timescale 1ns/1ns

module top_color (
    input clk,
    input rst,
    input [127:0] patch_flat_r,
    input [127:0] patch_flat_g,
    input [127:0] patch_flat_b,
    input [39:0] wx_flat,
    input [39:0] wy_flat,
    output [15:0] pixel_out_r,
    output [15:0] pixel_out_g,
    output [15:0] pixel_out_b
);

    // Instantiate R Channel Interpolator
    bicubic_interpolator interp_r (
        .clk(clk),
        .rst(rst),
        .patch_flat(patch_flat_r),
        .wx_flat(wx_flat),
        .wy_flat(wy_flat),
        .result(pixel_out_r)
    );

    // Instantiate G Channel Interpolator
    bicubic_interpolator interp_g (
        .clk(clk),
        .rst(rst),
        .patch_flat(patch_flat_g),
        .wx_flat(wx_flat),
        .wy_flat(wy_flat),
        .result(pixel_out_g)
    );

    // Instantiate B Channel Interpolator
    bicubic_interpolator interp_b (
        .clk(clk),
        .rst(rst),
        .patch_flat(patch_flat_b),
        .wx_flat(wx_flat),
        .wy_flat(wy_flat),
        .result(pixel_out_b)
    );

endmodule