class simp_agent extends uvm_agent;
    simp_port_cfg port_cfg;
    simp_vif_t    vif;

    simp_sequencer sequencer;
    simp_monitor   monitor;
    simp_driver    driver;

    `uvm_component_utils( simp_agent )
    function new(string name="simp_agent", uvm_component parent = null);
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

        monitor = simp_monitor::type_id::create("monitor", this);
        if( port_cfg.is_active ) begin
            sequencer = simp_sequencer::type_id::create("sequencer", this);
            if( port_cfg.is_master ) begin
                driver = simp_driver_master::type_id::create("driver", this);
            end else begin
                driver = simp_driver_slave:: type_id::create("driver", this);
            end
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        if( driver != null && sequencer != null ) begin
            driver.seq_item_port.connect( sequencer.seq_item_export );
        end
    endfunction

endclass