class simp_monitor extends uvm_driver;

    simp_port_cfg port_cfg;
    simp_vif_t    vif;

    uvm_analysis_port#(simp_transaction) item_observed_port;

    `uvm_component_utils( simp_monitor )
    function new(string name="simp_monitor", uvm_component parent = null);
        super.new(name, parent);
        item_observed_port = new("item_observed_port", this);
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

    task wait_reset_active();
        wait(vif.arst_n == 0);
    endtask
    task wait_reset_release();
        @(vif.CLK_Monitor iff vif.arst_n == 1);
    endtask
    
    task do_reset();
        // Nothing to do
    endtask
    task do_monitor();
        simp_transaction item = new();
        @(vif.CLK_Monitor iff vif.CLK_Monitor.valid == 1'b1);
        item.data = vif.CLK_Monitor.data;
        item_observed_port.write( item );
    endtask

    task run_phase(uvm_phase phase);
        do_reset();
        wait_reset_active();
        forever begin
            wait_reset_release();
            fork forever begin // Main monitor loop
                do_monitor();
            end join_none
            wait_reset_active();
            disable fork; // stops main monitor loop
            do_reset();
        end
    endtask

endclass