// class seq_simp_random extends uvm_sequence;
class seq_simp_random extends uvm_sequence#( simp_pkg::simp_transaction );
    `uvm_declare_p_sequencer(simp_pkg::simp_sequencer)

    typedef simp_pkg::simp_transaction simp_xact_t;

    typedef enum {
        DELAY_ZERO,
        DELAY_NORMAL,
        DELAY_MAX
    } delay_mode_e;
    rand delay_mode_e delay_mode;

    constraint dist_delay_mode {
        delay_mode dist { // Specifies, how often given parameter values are randomized (weighted randomziation)
            DELAY_ZERO   := 25,
            DELAY_NORMAL := 50,
            DELAY_MAX    := 25
        };
    }

    function void my_randomize();
        int x = $urandom_range(1, 25 + 50 + 25); // Trying to randomize the distribution for above "dist_delay_mode" constraint
        if     ( x <= 25      ) begin delay_mode = DELAY_ZERO;   end
        else if( x <= 25 + 50 ) begin delay_mode = DELAY_NORMAL; end
        else                    begin delay_mode = DELAY_MAX;    end
    endfunction

    task body();
        `uvm_create(req);
        `ifdef NORAND
            req.my_randomize();
            if( delay_mode == DELAY_ZERO ) begin req.delay = 0;  end
            if( delay_mode == DELAY_MAX  ) begin req.delay = 16; end
        `else
            // if(! std::randomize(req) with {
            //     (delay_mode == DELAY_ZERO) -> { req.delay == 0; }
            //     (delay_mode == DELAY_MAX)  -> { req.delay == 16; }
            if(! req.randomize() with {
                (delay_mode == DELAY_ZERO) -> { delay == 0; }
                (delay_mode == DELAY_MAX)  -> { delay == 16; }
            }) begin
                `uvm_fatal("RAND", "Failed randomization!!");
            end
        `endif
        `uvm_send(req);
    endtask

    `uvm_object_utils_begin(seq_simp_random)
        `uvm_field_enum( delay_mode_e, delay_mode, UVM_DEFAULT )
    `uvm_object_utils_end
    function new(string name = "seq_simp_random");
        super.new(name);
        set_automatic_phase_objection(1); // Forbids the simulation to end, before the sequence completes
    endfunction

endclass

class seq_test_random extends uvm_sequence;
    `uvm_declare_p_sequencer(top_sequencer)

    typedef simp_pkg::simp_transaction simp_xact_t;

    rand int unsigned repeats;
    constraint default_repeats {
        soft repeats == 1;
    }

    // Normally, this virtual sequence would distribute some sequences to all agents, that should partake in given test
    // However, I didn't make more than one DUT interface, that has an sensible agent with a driver, so we have just one single subsequence
    rand seq_simp_random seq_m;

    function void my_randomize();
        repeats = 1;
        seq_m.my_randomize();
    endfunction

    function void prepare();
        `uvm_create_on( seq_m, p_sequencer.seqr_m );
    endfunction

    task body();
        repeat( repeats ) begin
            `uvm_send(seq_m);
        end
    endtask

    `uvm_object_utils_begin(seq_test_random)
        `uvm_field_int( repeats,  UVM_DEFAULT | UVM_DEC )
        `uvm_field_object( seq_m, UVM_DEFAULT )
    `uvm_object_utils_end
    function new(string name = "seq_test_random");
        super.new(name);
        set_automatic_phase_objection(1); // Forbids the simulation to end, before the sequence completes
    endfunction

endclass
