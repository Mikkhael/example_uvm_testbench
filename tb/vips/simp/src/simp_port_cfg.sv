class simp_port_cfg extends uvm_object;

    bit is_active = 0;
    bit is_master = 0;
    int unsigned data_w = MAX_DATA_W;

    `uvm_object_utils_begin( simp_port_cfg )
        `uvm_field_int( is_active, UVM_DEFAULT )
        `uvm_field_int( is_master, UVM_DEFAULT )
        `uvm_field_int( data_w,    UVM_DEFAULT )
    `uvm_object_utils_end
    function new(string name="simp_port_cfg");
        super.new(name);
    endfunction

endclass
