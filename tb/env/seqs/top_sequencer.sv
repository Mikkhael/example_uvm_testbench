class top_sequencer extends uvm_sequencer;
    
    simp_pkg::simp_sequencer seqr_m;
    simp_pkg::simp_sequencer seqr_s;

    typedef simp_pkg::simp_transaction simp_xact_t;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    `uvm_component_utils(top_sequencer)
    function new(string name = "top_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass