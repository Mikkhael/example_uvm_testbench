@echo off
qrun -uvm -uvmhome uvm-1.2 ^
    -filemap ^
        rtl\dut.sv ^
    -end ^
    -filemap ^
        +incdir+tb\vips\simp\ ^
        tb\vips\simp\simp_if.sv ^
        tb\vips\simp\simp_pkg.sv ^
    -end ^
    -filemap ^
        +incdir+tb\ ^
        +incdir+tb\env\ ^
        tb\env\top_env_pkg.sv ^
    -end ^
    -filemap ^
        +incdir+tb\tests\ ^
        tb\tests\tests_pkg.sv ^
    -end ^
    -filemap ^
        +incdir+tb\ ^
        +incdir+tb\top ^
        tb\top\tb_top.sv ^
    -end ^
    +define+NORAND ^
    +UVM_TESTNAME=test_random ^
    -c -do "run -all; quit -f;"
    @REM +acc -gui -do "add wave /tb_top/u_dut/* /tb_top/vif_m/* /tb_top/vif_s/*"
