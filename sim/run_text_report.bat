@echo off
REM ============================================================================
REM File Name   : run_text_report.bat
REM Description : Runs simulation in command-line mode (No GUI).
REM               Generates and prints coverage report to terminal.
REM ============================================================================

echo [INFO] Running Coverage in Text Mode (Fix)...

if exist work rmdir /s /q work
vlib work
vmap work work

echo [INFO] Compiling...
vlog -work work -sv -suppress 12110 +cover=bcesf ../verilog/bicubic_interpolator.v
vlog -work work -sv -suppress 12110 +cover=bcesf ../verilog/top_color.v
vlog -work work -sv -suppress 12110 top_tb.sv

echo [INFO] Simulation Running...
REM ============================================================
REM [CRITICAL] Added "onfinish stop;"
REM This ensures simulation pauses instead of quitting immediately,
REM allowing the coverage report to be printed.
REM ============================================================

vsim -c -coverage -voptargs=+acc -suppress 12110 work.top_tb -do "onfinish stop; run -all; echo =================COVERAGE REPORT=================; coverage report -detail -byfile; echo =================================================; quit"

echo [INFO] Done! Check the report above.
pause