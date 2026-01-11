@echo off
REM ============================================================================
REM File Name   : run_gui.bat
REM Description : Starts QuestaSim GUI mode for waveform debugging.
REM               Loads the design but does NOT auto-run (Safe Mode).
REM ============================================================================

echo [INFO] Starting GUI Mode (Safe)...

if exist work rmdir /s /q work
vlib work
vmap work work

echo [INFO] Compiling...
vlog -work work -sv -suppress 12110 +cover=bcesf ../verilog/bicubic_interpolator.v
vlog -work work -sv -suppress 12110 +cover=bcesf ../verilog/top_color.v
vlog -work work -sv -suppress 12110 top_tb.sv

echo [INFO] Loading Simulation...
REM [NOTE] Removed '-do "run -all"' to prevent auto-exit.
REM Load simulation only. User needs to type 'run -all' manually.
vsim -coverage -voptargs=+acc -suppress 12110 work.top_tb

pause