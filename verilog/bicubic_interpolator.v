// =============================================================================
// File Name   : bicubic_interpolator.v
// Module Name : bicubic_interpolator
// Author      : baoqinghao
// Date        : 2026-01-11
// Description : Core Bicubic Interpolation Logic.
//               Performs 2-stage convolution (Row then Column).
// =============================================================================

`timescale 1ns/1ns

module bicubic_interpolator (
    input wire clk,
    input wire rst,
    input wire [127:0] patch_flat,  // 16 packed 8-bit pixels
    input wire [39:0] wx_flat,      // 4 packed 10-bit horizontal weights
    input wire [39:0] wy_flat,      // 4 packed 10-bit vertical weights
    output reg [15:0] result        // Interpolation result
);

    // --- Unpack Logic ---
    wire [7:0] patch [0:15];
    
    // Weights are 10-bit signed integers (-512 to +511)
    wire signed [9:0] wx [0:3]; 
    wire signed [9:0] wy [0:3];

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin: UNPACK_PATCH
            assign patch[i] = patch_flat[i*8 +: 8];
        end
        for (i = 0; i < 4; i = i + 1) begin: UNPACK_WEIGHTS
            // Cast to signed 10-bit directly
            assign wx[i] = $signed(wx_flat[i*10 +: 10]); 
            assign wy[i] = $signed(wy_flat[i*10 +: 10]);
        end
    endgenerate

    // --- Stage 1: Row Interpolation ---
    reg signed [20:0] temp_row [0:3]; 
    
    integer r;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            temp_row[0] <= 0; temp_row[1] <= 0; temp_row[2] <= 0; temp_row[3] <= 0;
        end else begin
            for (r = 0; r < 4; r = r + 1) begin
                temp_row[r] <= $signed({1'b0, patch[r*4+0]}) * wx[0] + 
                               $signed({1'b0, patch[r*4+1]}) * wx[1] + 
                               $signed({1'b0, patch[r*4+2]}) * wx[2] + 
                               $signed({1'b0, patch[r*4+3]}) * wx[3];
            end
        end
    end

    // --- Stage 2: Column Interpolation & Output ---
    reg signed [31:0] final_sum; 
    
    // Temp variable for normalization
    reg signed [31:0] shifted;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            final_sum <= 0;
            result <= 0;
            shifted = 0;
        end else begin
            // 1. Column Interpolation
            final_sum = temp_row[0] * wy[0] + 
                        temp_row[1] * wy[1] + 
                        temp_row[2] * wy[2] + 
                        temp_row[3] * wy[3];
            
            // 2. Normalization (Right shift 14 bits)
            shifted = final_sum >>> 14; 
            
            // 3. Saturation Logic (Clamp 0-255)
            if (final_sum < 0) begin
                // Clamp negative values to 0
                result <= 0;
            end else begin
                // Check for overflow (>255)
                if (shifted > 255)
                    result <= 255;
                else
                    result <= shifted[7:0]; // Take lower 8 bits
            end
        end
    end

endmodule