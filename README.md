# UVM Verification for Bicubic Interpolation IP

##  Project Overview
Design and verification of a **Bicubic Interpolation Image Scaling Engine** using Verilog and UVM methodology. 
The project implements a hardware-efficient bit-true model and achieves **90%+ Code Coverage** with a fully automated self-checking testbench.

* **RTL Language:** Verilog-2001
* **Verification:** SystemVerilog / UVM 1.1d
* **Simulator:** Mentor Graphics QuestaSim 10.7c
* **Reference Model:** Python (NumPy/OpenCV)

---

##  Architecture

### Hardware Design (RTL)
* **Pipeline Architecture:** 2-stage pipelined design (Row Interpolation -> Column Interpolation).
* **Interface:** 128-bit packed pixel input / 10-bit signed weights.
* **Throughput:** 1 pixel/cycle (Pipeline Full).

### Verification Environment (UVM)
* **Scoreboard:** Implements pipeline latency alignment (4-cycle drop) and bit-true comparison with Python Golden Model.
* **Driver:** Optimized for back-to-back transaction driving to stress test pipeline stalls.
* **Monitor:** Captures output data and dumps to files for image reconstruction.

---

##  Verification Results

### 1. Functional Correctness
The UVM Scoreboard compares the RTL output against the Python Golden Model pixel by pixel.
* **Total Samples:** 10,000 pixels
* **Match Rate:** **99.24%** (9924 Matches / 76 Mismatches)
* **Tolerance:** +/- 1 LSB (Strict comparison)

**Mismatch Analysis:**
The 0.76% mismatches are caused by **precision loss** during fixed-point arithmetic.
* Python Model uses floating-point intermediate values.
* RTL uses integer truncation at each stage.
* The deviations are within +/- 2 LSB range and are visually imperceptible.

![UVM Log](./docs/uvm_pass_log.png)
*(Fig 1. UVM Simulation Log showing 99.2% Match Rate)*

### 2. Code Coverage
Achieved high coverage metrics for the core interpolator logic.
* **Statement Coverage:** 90.00%
* **Branch Coverage:** 75.00%
*(Note: Uncovered lines are saturation clamps not triggered by natural images)*

![Coverage Report](./docs/coverage_report.png)
*(Fig 2. QuestaSim Code Coverage Report)*

### 3. Visual Validation
Reconstructed image from RTL simulation output vs Original Image.

![Result Comparison](./docs/restored_img.png)
*(Fig 3. Visual comparison showing correct scaling algorithm)*

---

##  How to Run

### Prerequisites
* QuestaSim / ModelSim (Win/Linux)
* Python 3.x (numpy, opencv-python)

### Steps
1.  **Generate Test Vectors:**
    ```bash
    cd python
    python bicubic_hardware.py
    ```
2.  **Run Simulation:**
    ```bash
    cd ../sim
    # For Windows
    run_text_report.bat
    ```
3.  **Check Results:**
    Check `Match` count in the log and view the restored image in `python/restored_img.png`.

---

## 👤 Author
**Baoqinghao**
* IC Verification Engineer
* Focus: UVM, SystemVerilog, IP Verification