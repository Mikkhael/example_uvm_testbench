class top_scoreboard extends uvm_scoreboard;
    
    virtual simp_if vif_m;
    virtual simp_if vif_s;
    simp_pkg::simp_port_cfg cfg_m;
    simp_pkg::simp_port_cfg cfg_s;

    typedef simp_pkg::simp_transaction simp_xact_t;

    `uvm_analysis_imp_decl(_m)
    `uvm_analysis_imp_decl(_s)

    uvm_analysis_imp_m#(simp_xact_t, top_scoreboard) imp_m;
    uvm_analysis_imp_s#(simp_xact_t, top_scoreboard) imp_s;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `helper_uvm_get( virtual simp_if,    vif_m );
        `helper_uvm_get( virtual simp_if,    vif_s );
        `helper_uvm_get( simp_pkg::simp_port_cfg, cfg_m );
        `helper_uvm_get( simp_pkg::simp_port_cfg, cfg_s );

        uvm_config_db#( virtual simp_if    )::set( this, "agent_m*", "vif",      vif_m );
        uvm_config_db#( virtual simp_if    )::set( this, "agent_s*", "vif",      vif_s );
        uvm_config_db#( simp_pkg::simp_port_cfg )::set( this, "agent_m*", "port_cfg", cfg_m );
        uvm_config_db#( simp_pkg::simp_port_cfg )::set( this, "agent_s*", "port_cfg", cfg_s );
    endfunction

    simp_xact_t slave_exp_queue [$];
    simp_xact_t slave_obs_queue [$];

    function void clear_queues();
        slave_exp_queue.delete();
        slave_obs_queue.delete();
    endfunction

    function void write_m(simp_xact_t item);
        `uvm_info("TOP LOG", $sformatf("Observed new transaction on Master interface:\n%s", item.sprint()), UVM_MEDIUM);
        // The DUT should negate the value, so we have to expect the negated value.
        // (xoring, with the bitmask, consisting of DATA_W number of ones)
        item.data = item.data ^ ((1 << DATA_W) - 1);
        slave_exp_queue.push_back(item);
    endfunction
    function void write_s(simp_xact_t item);
        `uvm_info("TOP LOG", $sformatf("Observed new transaction on Slave interface:\n%s", item.sprint()), UVM_MEDIUM);
        slave_obs_queue.push_back(item);
    endfunction

    task process_slave();
        simp_xact_t item_obs;
        simp_xact_t item_exp;
        wait( slave_obs_queue.size() > 0 );
        item_obs = slave_obs_queue.pop_front();
        if( slave_exp_queue.size() == 0 ) begin
            `uvm_error("TOP_SIMP_SLAVE_CHECK_TRANFER", $sformatf("Observed orphaned output simp transaction:\n%s", item_obs.sprint()));
        end else begin
            item_exp = slave_exp_queue.pop_front();
            if( item_exp.data != item_obs.data ) begin
                `uvm_error("TOP_SIMP_SLAVE_CHECK_TRANFER", $sformatf("Simp transaction data check FAILED: exp:h'%h obs:h'%h", item_exp.data, item_obs.data))
            end else begin
                `uvm_info("TOP_SIMP_SLAVE_CHECK_TRANFER", $sformatf("Simp transaction data check PASSED: h'%h", item_obs.data), UVM_LOW)
            end
        end
    endtask

    task wait_reset_active();
        wait(vif_s.arst_n == 0);
    endtask
    task wait_reset_release();
        @(vif_s.clk iff vif_s.arst_n == 1);
    endtask

    task run_phase(uvm_phase phase);
        forever begin
            clear_queues();
            wait_reset_release();
            fork
                forever begin process_slave(); end
            join_none
            wait_reset_active();
            disable fork;
        end
    endtask

    `uvm_component_utils(top_scoreboard)
    function new(string name = "top_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        imp_m = new("imp_m", this);
        imp_s = new("imp_s", this);
    endfunction

endclass