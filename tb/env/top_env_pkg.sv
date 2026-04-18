package top_env_pkg;

`include "uvm_macros.svh"
import uvm_pkg::*;

`include "top_params.svh"

`define helper_uvm_get(type, name) \
    if(! uvm_config_db#( type )::get( this, "", `"name`", name )) begin \
        `uvm_fatal("ENV", `"Cannot get 'name' !`"); \
    end \

`include "scoreboards/top_scoreboard.sv"
`include "seqs/top_sequencer.sv"
`include "seqs/top_seqs_collection.sv"
`include "top_env.sv"

endpackage