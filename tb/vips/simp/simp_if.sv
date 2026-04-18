`include "simp_defines.svh"

interface simp_if;

parameter int unsigned DATA_W = `SIMP_MAX_DATA_W;
typedef logic [DATA_W-1:0] data_t;

logic clk;
logic arst_n;

data_t data;
logic  valid;

clocking CLK_Monitor @(posedge clk);
    input data;
    input valid;
endclocking
clocking CLK_Slave @(posedge clk);
    input data;
    input valid;
endclocking
clocking CLK_Master @(posedge clk);
    output data;
    output valid;
endclocking

endinterface