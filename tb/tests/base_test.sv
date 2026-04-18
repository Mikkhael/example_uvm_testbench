class base_test extends uvm_test;

    top_env m_top_env;
    
    simp_pkg::simp_port_cfg cfg_m;
    simp_pkg::simp_port_cfg cfg_s;

    function void create_simp_cfg(simp_pkg::simp_port_cfg cfg, bit is_master);
        cfg.data_w = 4;
        if(is_master) begin
            cfg.is_master = 1'b1;
            cfg.is_active = 1'b1;
        end else begin
            cfg.is_master = 1'b0;
            cfg.is_active = 1'b0;
        end
    endfunction

    function void build_phase(uvm_phase phase);
        `uvm_info("TEST", "Starting build phase...", UVM_LOW);
        super.build_phase(phase);

        cfg_m = simp_pkg::simp_port_cfg::type_id::create("cfg_m", this);
        cfg_s = simp_pkg::simp_port_cfg::type_id::create("cfg_s", this);

        create_simp_cfg(cfg_m, 1);
        create_simp_cfg(cfg_s, 0);

        uvm_config_db#( simp_pkg::simp_port_cfg )::set( this, "m_top_env*", "cfg_m", cfg_m );
        uvm_config_db#( simp_pkg::simp_port_cfg )::set( this, "m_top_env*", "cfg_s", cfg_s );
        
        m_top_env = top_env::type_id::create( "m_top_env", this );
        
        `uvm_info("TEST", "Exiting build phase...", UVM_LOW);
    endfunction
    
    virtual task run_phase_impl(uvm_phase phase); endtask

    task run_phase(uvm_phase phase);
        `uvm_info("TEST", "Starting test...", UVM_LOW);
        phase.raise_objection(this);
        `uvm_info("TEST", "Raising test objection...", UVM_LOW);
        run_phase_impl(phase);
        `uvm_info("TEST", "Waiting drain time...", UVM_LOW);
        #1000ns; // Wait some drain time;
        `uvm_info("TEST", "Dropping test objection...", UVM_LOW);
        phase.drop_objection(this);
        `uvm_info("TEST", "Test done!", UVM_LOW);
    endtask

    `uvm_component_utils(base_test)
    function new(string name="base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass