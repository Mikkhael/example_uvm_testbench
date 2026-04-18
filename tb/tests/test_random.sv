class test_random extends base_test;
    `uvm_component_utils(test_random)
    function new(string name="test_random", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_phase_impl(uvm_phase phase); 
        seq_test_random seq;
        seq = seq_test_random::type_id::create( "seq", this );
        seq.set_sequencer( m_top_env.env_sequencer );
        seq.prepare();
        `ifdef NORAND
            seq.my_randomize();
            seq.repeats = 5;
        `else // NORAND
            // if(! std::randomize(seq) with {
            //     seq.repeats == 5;
            if(! seq.randomize() with {
                repeats == 5;
            }) begin
                `uvm_fatal("RAND", "Failed randomization!!");
            end
        `endif // NORAND
        `uvm_info("TEST", $sformatf("Starting test sequence:\n%s", seq.sprint()), UVM_LOW);
        seq.start( seq.get_sequencer() );
    endtask

endclass