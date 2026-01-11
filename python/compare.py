#!/usr/bin/env python3
# ==============================================================================
# File Name   : verify_logic.py
# Author      : baoqinghao
# Date        : 2026-01-11
# Description : Simple demonstration of the underlying matrix math for interview.
# ==============================================================================

import numpy as np


def verify_logic():
    """
    Demonstrates the separable convolution principle.
    """
    # Simulate a 4x4 pixel patch (All 1s)
    patch = np.ones((4, 4))

    # Simulate normalized weights
    wx = np.array([0.2, 0.3, 0.3, 0.2])
    wy = np.array([0.2, 0.3, 0.3, 0.2])

    # Core Formula: Result = Wy * (Patch * Wx)
    # The order (Row then Col) matches the RTL pipeline.

    step1 = np.dot(patch, wx)  # Row Interpolation
    result = np.dot(step1, wy)  # Column Interpolation

    print(f"Hardware Logic Demo:")
    print(f"Input: 4x4 ones, Weights: Uniform")
    print(f"Expected Output: Close to 1.0 -> {result}")


if __name__ == "__main__":
    verify_logic()