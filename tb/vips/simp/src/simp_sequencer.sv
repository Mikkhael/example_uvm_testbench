class simp_sequencer extends uvm_sequencer#( simp_transaction );

    simp_port_cfg port_cfg;
    virtual simp_if vif;

    `uvm_component_utils( simp_sequencer )
    function new(string name="simp_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(! uvm_config_db#(simp_port_cfg)::get( this, "", "port_cfg", port_cfg )) begin
            `uvm_fatal("SIMP", "Cannot get port cfg!");
        end
        if(! uvm_config_db#(virtual simp_if)::get( this, "", "vif", vif )) begin
            `uvm_fatal("SIMP", "Cannot get virtual interface!");
        end
    endfunction
endclass