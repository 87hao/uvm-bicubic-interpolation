#!/usr/bin/env python3
# ==============================================================================
# File Name   : calc_psnr.py
# Author      : baoqinghao
# Date        : 2026-01-11
# Description : Calculates PSNR (Peak Signal-to-Noise Ratio) to evaluate
#               image quality between two images.
# ==============================================================================

import cv2
import numpy as np


def calc_psnr(img1_path, img2_path):
    img1 = cv2.imread(img1_path)
    img2 = cv2.imread(img2_path)

    if img1 is None or img2 is None:
        print("Error: Image not found.")
        return

    # Ensure dimensions match for comparison
    if img1.shape != img2.shape:
        print("Warning: Resizing img2 to match img1 for comparison.")
        img2 = cv2.resize(img2, (img1.shape[1], img1.shape[0]))

    # Calculate MSE (Mean Squared Error)
    mse = np.mean((img1.astype(np.float64) - img2.astype(np.float64)) ** 2)

    if mse == 0:
        print("Perfect Match! PSNR = Inf")
        return

    # Calculate PSNR
    psnr = 20 * np.log10(255.0 / np.sqrt(mse))
    print(f"PSNR Result: {psnr:.2f} dB")
    print("(Note: >30dB is generally considered excellent quality)")


if __name__ == "__main__":
    # Example usage: compare restored image with original (or reference)
    calc_psnr("restored_img.png", "test_img.jpg")