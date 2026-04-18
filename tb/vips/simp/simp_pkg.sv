package simp_pkg;

// Standardowe importy, żeby skożystać z UVM'a
`include "uvm_macros.svh"
import uvm_pkg::*;

// Importy wszystkich plików śrócłwoych VIP'a
`include "simp_defines.svh"
parameter MAX_DATA_W = `SIMP_MAX_DATA_W;

typedef virtual simp_if simp_vif_t;

`include "src/simp_port_cfg.sv"
`include "src/simp_transaction.sv"
`include "src/simp_sequencer.sv"
`include "src/simp_driver.sv"
`include "src/simp_monitor.sv"
`include "src/simp_agent.sv"

endpackage