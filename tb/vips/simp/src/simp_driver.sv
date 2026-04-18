class simp_driver extends uvm_driver#( simp_transaction );

    simp_port_cfg port_cfg;
    simp_vif_t    vif;

    `uvm_component_utils( simp_driver )
    function new(string name="simp_driver", uvm_component parent = null);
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

    task wait_reset_active();
        wait(vif.arst_n == 0);
    endtask
    
    virtual task wait_reset_release(); endtask
    virtual task do_reset(); endtask
    virtual task do_drive(simp_transaction item); endtask

    task run_phase(uvm_phase phase);
        do_reset();
        wait_reset_active();
        forever begin
            wait_reset_release();
            fork forever begin // Main driver loop
                simp_transaction item;
                seq_item_port.get_next_item(item);
                do_drive(item);
                seq_item_port.item_done();
            end join_none
            wait_reset_active();
            disable fork; // stops main driver loop
            do_reset();
        end
    endtask

endclass

class simp_driver_slave extends simp_driver;
    `uvm_component_utils( simp_driver_slave )
    function new(string name="simp_driver_slave", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task wait_reset_release();
        @(vif.CLK_Slave iff vif.arst_n == 1);
    endtask
    virtual task do_reset();
        // Nothing to do    
    endtask
    virtual task do_drive(simp_transaction item);
        // Noting to do (this interface has no signals, that are driven by the slave)
        // TODO - extend this interface in the future, to add such functionality
    endtask
endclass

class simp_driver_master extends simp_driver;
    `uvm_component_utils( simp_driver_master )
    function new(string name="simp_driver_master", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task wait_reset_release();
        @(vif.CLK_Master iff vif.arst_n == 1);
    endtask
    virtual task do_reset();
        vif.CLK_Master.valid <= 1'b0;
        vif.CLK_Master.data  <= 'x;
    endtask
    virtual task do_drive(simp_transaction item);
        repeat( item.delay ) begin // Wait 'item.delay' number of clock cycles
            @(vif.CLK_Master);
        end
        vif.CLK_Master.valid <= 1'b1;
        vif.CLK_Master.data  <= item.data;
        @(vif.CLK_Master);
        vif.CLK_Master.valid <= 1'b0;
        vif.CLK_Master.data  <= 'x;
    endtask
endclass