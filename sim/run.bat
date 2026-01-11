@echo off
setlocal
REM ============================================================================
REM File Name   : run.bat
REM Description : Standard Simulation Script with cleaning, compiling, and running.
REM               Supports custom testbench argument.
REM ============================================================================

REM ================= Configuration =================
set RTL_DIR=../verilog
set DEFAULT_TB=top_tb.sv

REM ================= Argument Parsing =================
if "%1"=="" (
    echo [INFO] No file specified. Using default: %DEFAULT_TB%
    set TB_FILE=%DEFAULT_TB%
) else (
    echo [INFO] User specified testbench: %1
    set TB_FILE=%1
)

echo.
echo ==============================================
echo       Step 1: Clean and Init Library
echo ==============================================
if exist work rmdir /s /q work
vlib work
vmap work work

echo.
echo ==============================================
echo       Step 2: Compile RTL (Design) with Coverage
echo ==============================================
REM +cover=bcesf enables code coverage collection
vlog -work work -sv -suppress 12110 +cover=bcesf %RTL_DIR%/bicubic_interpolator.v
if errorlevel 1 goto error

vlog -work work -sv -suppress 12110 +cover=bcesf %RTL_DIR%/top_color.v
if errorlevel 1 goto error

echo.
echo ==============================================
echo       Step 3: Compile UVM TB (%TB_FILE%)
echo ==============================================
REM TB does not need coverage collection
vlog -work work -sv -suppress 12110 %TB_FILE%
if errorlevel 1 goto error

echo.
echo ==============================================
echo       Step 4: Run Simulation with Coverage
echo ==============================================
REM -coverage enables coverage logic
REM coverage report generates the text file
vsim -c -coverage -voptargs=+acc -suppress 12110 work.top_tb -do "run -all; coverage report -file coverage_report.txt -byfile -detail; quit"

echo.
echo ==============================================
echo       SIMULATION FINISHED
echo ==============================================
goto end

:error
echo.
echo [ERROR] Compilation Failed! Please check the logs above.
pause
exit /b 1

:end