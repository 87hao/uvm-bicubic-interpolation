#!/usr/bin/env python3
# ==============================================================================
# File Name   : bicubic_hardware.py
# Author      : baoqinghao
# Date        : 2026-01-11
# Description : Hardware-bit-true reference model for Bicubic Interpolation.
#               Generates test vectors (Image Patches, Weights) and
#               Golden Results for UVM simulation.
# ==============================================================================

import cv2
import numpy as np
import os


# ==============================================================================
# 1. Mathematical Foundation (Cubic Weight Function)
# ==============================================================================
def cubic_weight(t):
    # Parameter 'a' usually taken as -0.5
    a = -0.5
    t = np.abs(t)
    return np.where(t <= 1,
                    (a + 2) * t ** 3 - (a + 3) * t ** 2 + 1,
                    np.where(t < 2,
                             a * t ** 3 - 5 * a * t ** 2 + 8 * a * t - 4 * a,
                             0))


# ==============================================================================
# 2. Hardware Simulation Model (Fixed-Point Arithmetic)
# ==============================================================================
def hardware_simulate(patch, wx, wy):
    """
    Simulates the Verilog fixed-point arithmetic behavior exactly.

    Args:
        patch: 4x4 pixel block [0-255]
        wx, wy: Quantized integer weights
    """
    # Force cast to float to prevent Python overflow during intermediate calculation,
    # but logically mimics the hardware accumulation behavior.
    patch = patch.astype(np.float32)
    wx = np.array(wx, dtype=np.float32)
    wy = np.array(wy, dtype=np.float32)

    results = []  # Store [R, G, B]

    # Process R, G, B channels independently
    for ch in range(3):
        p_ch = patch[:, :, ch]

        # --- Stage 1: Row Interpolation ---
        # Verilog equivalent: temp_row = p0*w0 + p1*w1 + p2*w2 + p3*w3
        row_res = np.dot(p_ch, wx)

        # --- Stage 2: Column Interpolation ---
        # Verilog equivalent: final_sum = row0*wy0 + ...
        final_res = np.dot(row_res, wy)

        # --- Stage 3: Normalization (Shift) ---
        # Verilog equivalent: result <= final_sum >>> 14
        # Note: Weights were scaled by 128 (2^7), so total scale is 2^14.
        val = int(final_res) >> 14

        # --- Stage 4: Saturation (Clamp) ---
        # Verilog equivalent: Clip to [0, 255]
        val = np.clip(val, 0, 255)

        results.append(val)

    return results  # Return [R, G, B]


# ==============================================================================
# 3. Core Processing: Patch Extraction & Weight Calculation
# ==============================================================================
def extract_patch_and_weights(img, src_x, src_y):
    h, w = img.shape[:2]

    # Find the top-left integer coordinate for the 4x4 block
    ix = int(np.floor(src_x))
    iy = int(np.floor(src_y))

    # Extract 4x4 pixel patch (Handle boundary by replication)
    patch = np.zeros((4, 4, 3), dtype=np.uint8)
    for dy in range(-1, 3):
        for dx in range(-1, 3):
            # Clip coordinates to image boundaries
            px = np.clip(ix + dx, 0, w - 1)
            py = np.clip(iy + dy, 0, h - 1)
            patch[dy + 1, dx + 1] = img[py, px]

    # Calculate fractional part for weights
    fx = src_x - ix
    fy = src_y - iy

    # Quantize Weights: Scale by 128 (2^7) to fit in 10-bit signed integer
    wx = [int(cubic_weight(fx + i - 1) * 128) for i in range(4)]
    wy = [int(cubic_weight(fy + i - 1) * 128) for i in range(4)]

    return patch, wx, wy


# ==============================================================================
# 4. Main Flow: File Generation
# ==============================================================================
def generate_input_files(image_path, scale, output_size, output_dir):
    os.makedirs(output_dir, exist_ok=True)

    # Read Image (OpenCV reads in BGR format)
    img = cv2.imread(image_path)
    if img is None:
        raise FileNotFoundError(f"Image not found: {image_path}")

    org_h, org_w = img.shape[:2]
    out_h, out_w = output_size

    print(f"Original Size: {org_w}x{org_h}")
    print(f"Target Size:   {out_w}x{out_h} (Scale: {scale})")

    # --- Center Crop Logic ---
    # Calculate offset to ensure we process the center of the image
    center_src_x = org_w / 2
    center_src_y = org_h / 2

    req_src_w = out_w / scale
    req_src_h = out_h / scale

    start_src_x = center_src_x - (req_src_w / 2)
    start_src_y = center_src_y - (req_src_h / 2)

    print(f"Sampling Start: ({start_src_x:.2f}, {start_src_y:.2f}) -> Centered Crop")
    print("Generating simulation vectors...")

    # Open all output files
    with open(os.path.join(output_dir, 'input_patch_r.txt'), 'w') as fr, \
            open(os.path.join(output_dir, 'input_patch_g.txt'), 'w') as fg, \
            open(os.path.join(output_dir, 'input_patch_b.txt'), 'w') as fb, \
            open(os.path.join(output_dir, 'input_wx.txt'), 'w') as fwx, \
            open(os.path.join(output_dir, 'input_wy.txt'), 'w') as fwy, \
            open(os.path.join(output_dir, 'golden_results.txt'), 'w') as fgold:

        for y in range(out_h):
            for x in range(out_w):
                # Map destination coordinate to source coordinate
                src_x = start_src_x + (x / scale)
                src_y = start_src_y + (y / scale)

                # Extract Data
                patch, wx, wy = extract_patch_and_weights(img, src_x, src_y)

                # --- 1. Write Input Patches (R, G, B separated) ---
                # Note: img is BGR, so patch[:,:,2] is R
                fr.write(''.join(f'{v:02X}' for v in patch[:, :, 2].flatten()) + '\n')
                fg.write(''.join(f'{v:02X}' for v in patch[:, :, 1].flatten()) + '\n')
                fb.write(''.join(f'{v:02X}' for v in patch[:, :, 0].flatten()) + '\n')

                # --- Write Weights (Handle Negative Values) ---
                # & 0x3FF converts negative numbers to 10-bit two's complement hex
                fwx.write(''.join(f'{w & 0x3FF:03X}' for w in wx) + '\n')
                fwy.write(''.join(f'{w & 0x3FF:03X}' for w in wy) + '\n')

                # --- 2. Calculate and Write Golden Result ---
                # Convert BGR patch to RGB for simulation model
                patch_rgb = patch[:, :, ::-1]
                golden = hardware_simulate(patch_rgb, wx, wy)  # [R, G, B]

                # Format: RRGGBB
                fgold.write(f"{golden[0]:02X}{golden[1]:02X}{golden[2]:02X}\n")

    print(f"✅ Generation Complete!\nOutput Directory: {output_dir}")
    print(f"Total Vectors: {out_h * out_w}")


if __name__ == "__main__":
    # Configuration
    image_path = "test_img.jpg"  # Ensure a large image exists here
    scale = 1.5  # Scaling factor
    output_size = (100, 100)  # Simulation output size (Tile)
    output_dir = "./sim_data"  # Output directory

    try:
        generate_input_files(image_path, scale, output_size, output_dir)
    except Exception as e:
        print(f"❌ Error: {e}")