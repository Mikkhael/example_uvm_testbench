@echo off
@REM echo " === Copy questas DPI === "
@REM copy C:\intelFPGA_lite\21.1\questa_fse\uvm-1.2\win64\uvm_dpi.dll .\uvm_dpi.dll
@REM echo " === Compile UVM VIVADO === "
@REM cmd /C xvlog -sv --relax -work UVM ^
@REM     -d UVM_CMDLINE_NO_DPI ^
@REM     -d UVM_HDL_NO_DPI ^
@REM     -i D:\Xilinx\Vivado\2023.2\data\system_verilog\uvm_1.2 ^
@REM     D:\Xilinx\Vivado\2023.2\data\system_verilog\uvm_1.2\xlnx_uvm_package.sv ^
@REM         || goto fail_label
echo " === Compile RTL === "
cmd /C xvlog -work RTL -sv rtl\dut.sv || goto fail_label
echo " === Compile SIMP VIP === "
cmd /C xvlog -work SIMP_VIP -sv -L UVM ^
    --include tb\vips\simp\ ^
    tb\vips\simp\simp_if.sv ^
    tb\vips\simp\simp_pkg.sv || goto fail_label
echo " === Compile TB ENV === " 
cmd /C xvlog -work TB_ENV -sv -L UVM ^
    -L SIMP_VIP ^
    --include tb\ ^
    --include tb\env\ ^
    tb\env\top_env_pkg.sv  || goto fail_label
echo " === Compile TB TESTS === " 
cmd /C xvlog -work TB_TESTS -sv -L UVM ^
    -L SIMP_VIP ^
    -L TB_ENV ^
    --include tb\ ^
    --include tb\tests\ ^
    tb\tests\tests_pkg.sv || goto fail_label
echo " === Compile TB TOP === "
cmd /C xvlog -work TB_TOP -sv -L UVM ^
    -L SIMP_VIP ^
    -L TB_ENV ^
    -L TB_TESTS ^
    --include tb\ ^
    tb\top\tb_top.sv || goto fail_label
echo " === Elaborate with 'tb_top' as toplevel module === "
cmd /C xelab TB_TOP.tb_top -s out_snapshot ^
    -L RTL -L UVM -L SIMP_VIP -L TB_ENV -L TB_TESTS -L TB_TOP ^
     || goto fail_label
    @REM --sv_lib uvm_dpi.dll ^
echo " === Run simulation === " 
cmd /C xsim out_snapshot -f xsim.plusargs.f --runall || goto fail_label
goto exit_label

:fail_label
echo " SCRIPT FAILED!! "

:exit_label