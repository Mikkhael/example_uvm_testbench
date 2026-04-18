class top_env extends uvm_env;
    

    virtual simp_if vif_m;
    virtual simp_if vif_s;
    simp_pkg::simp_port_cfg cfg_m;
    simp_pkg::simp_port_cfg cfg_s;
    simp_pkg::simp_agent agent_m;
    simp_pkg::simp_agent agent_s;

    top_sequencer  env_sequencer;
    top_scoreboard scoreboard;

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

        agent_m = simp_pkg::simp_agent::type_id::create( "agent_m", this );
        agent_s = simp_pkg::simp_agent::type_id::create( "agent_s", this );

        scoreboard    = top_scoreboard::type_id::create( "scoreboard",    this );
        env_sequencer = top_sequencer:: type_id::create( "env_sequencer", this );
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // $display("imp_m = %p", scoreboard.imp_m);
        // $display("imp_s = %p", scoreboard.imp_s);
        agent_m.monitor.item_observed_port.connect( scoreboard.imp_m );
        agent_s.monitor.item_observed_port.connect( scoreboard.imp_s );

        env_sequencer.seqr_m = agent_m.sequencer;
        env_sequencer.seqr_s = agent_s.sequencer;
    endfunction

    `uvm_component_utils(top_env)
    function new(string name = "top_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass