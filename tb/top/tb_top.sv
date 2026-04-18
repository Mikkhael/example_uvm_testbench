module tb_top;


`include "uvm_macros.svh"
import uvm_pkg::*;
import tests_pkg::*;

`include "top_params.svh"

logic clk = 0;
initial forever begin #10; clk = !clk; end

logic arst_n = 0;
initial begin
    #35;
    arst_n = 1;
end

simp_if vif_m();
simp_if vif_s();

assign vif_m.clk = clk;
assign vif_s.clk = clk;

assign vif_m.arst_n = arst_n;
assign vif_s.arst_n = arst_n;

wire [DATA_W-1 : 0] data_i;
wire [DATA_W-1 : 0] data_o;
wire                valid_i;
wire                valid_o;

assign data_i  = vif_m.data;
assign valid_i = vif_m.valid;

assign vif_s.data  = data_o;
assign vif_s.valid = valid_o;

// always @(*) begin
//     vif_s.data  = data_o;
//     vif_s.valid = valid_o;
// end

dut #( 
    .DATA_W( DATA_W )    
) u_dut (
    .clk_i   ( clk     ),
    .arst_ni ( arst_n  ),
    .valid_i ( valid_i ),
    .data_i  ( data_i  ),
    .valid_o ( valid_o ),
    .data_o  ( data_o  )
);



initial begin
    string test_name;
    uvm_config_db#(virtual simp_if)::set(uvm_root::get(), "*", "vif_m", vif_m);
    uvm_config_db#(virtual simp_if)::set(uvm_root::get(), "*", "vif_s", vif_s);
    
    // Start UVM
    run_test(); 
    
    // // Normally, the above "run_test()" would be done with this command, The test would be run depending on the value of the UVM_TESTNAME argument
    // // ...but I think I broke something, when connecting UVM to Vivado, so I have to extract the argument manually.
    // if(! $value$plusargs("UVM_TESTNAME=%s", test_name)) begin
    //     $error("'UVM_TESTNAME' was not provided!"); 
    //     $stop;
    // end
    // run_test( test_name );
end

// initial begin
//     $display("WOLOLo");
//     $stop;
// end

endmodule