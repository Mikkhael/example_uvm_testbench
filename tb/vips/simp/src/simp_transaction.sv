typedef class simp_sequencer;
class simp_transaction extends uvm_sequence_item;
    `uvm_declare_p_sequencer(simp_sequencer) // Declares a variable "p_sequencer" that is of type "simp_sequencer", instead of a generic "uvm_sequencer"
                                             // It is set inside the set_sequencer method

    simp_port_cfg port_cfg;
    function void set_port_cfg(simp_port_cfg port_cfg);
        this.port_cfg = port_cfg;
    endfunction
    function void set_sequencer(uvm_sequencer_base sequencer); // Override, to set port_cfg
        super.set_sequencer(sequencer);
        set_port_cfg(p_sequencer.port_cfg);
    endfunction

    typedef logic [MAX_DATA_W-1 : 0] data_t;
    rand data_t data;

    constraint valid_data_w {
        (data >> port_cfg.data_w) == 0; // forces all bits, ouside of data bus width, to be 0
    }

    rand int unsigned delay;
    constraint reasonable_delay {
        soft delay inside {[0 : 16]};
    }

    function void my_randomize();
        data  = $urandom_range(0, (1 << port_cfg.data_w) - 1);
        delay = $urandom_range(0, 16);
    endfunction

    `uvm_object_utils_begin( simp_transaction )
        `uvm_field_int( data,  UVM_DEFAULT )
        `uvm_field_int( delay, UVM_DEFAULT )
    `uvm_object_utils_end
    function new(string name="simp_transaction");
        super.new(name);
    endfunction

endclass