#!/usr/bin/env python3
# ==============================================================================
# File Name   : resize.py
# Author      : baoqinghao
# Date        : 2026-01-11
# Description : Reconstructs the image from UVM/RTL simulation output files.
# ==============================================================================

import numpy as np
import cv2
import os


def read_hex_file(filepath, h, w):
    """
    Reads a hex text file and converts it to a numpy array.
    Handles insufficient data by padding with zeros.
    """
    with open(filepath, 'r') as f:
        # Read hex strings and convert to integers
        data = [int(line.strip(), 16) for line in f if line.strip()]

    arr = np.array(data, dtype=np.uint8)

    # Pad if simulation data is incomplete (e.g., due to pipeline drain issues)
    if len(arr) < h * w:
        print(f"Warning: {filepath} has insufficient data. Padding with 0s.")
        arr = np.pad(arr, (0, h * w - len(arr)))
    elif len(arr) > h * w:
        arr = arr[:h * w]

    return arr.reshape((h, w))


if __name__ == "__main__":
    # Configuration must match bicubic_hardware.py
    H, W = 100, 100
    sim_dir = "./sim_data"  # Path to UVM output files

    try:
        print("Reading simulation outputs...")
        r = read_hex_file(os.path.join(sim_dir, "output_r.txt"), H, W)
        g = read_hex_file(os.path.join(sim_dir, "output_g.txt"), H, W)
        b = read_hex_file(os.path.join(sim_dir, "output_b.txt"), H, W)

        # Merge channels (OpenCV uses BGR order)
        img = cv2.merge([b, g, r])

        output_file = "restored_img.png"
        cv2.imwrite(output_file, img)
        print(f"✅ Image restored successfully: {output_file}")

    except Exception as e:
        print(f"❌ Restoration Failed: {e}")