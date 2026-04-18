module dut #(
    parameter int unsigned DATA_W = 1
) (
    input  wire                clk_i,
    input  wire                arst_ni,
    input  wire [DATA_W-1 : 0] data_i,
    input  wire                valid_i,
    output wire [DATA_W-1 : 0] data_o,
    output wire                valid_o
);

logic [DATA_W : 0] skid_1;
logic [DATA_W : 0] skid_2;
logic [DATA_W : 0] out_r;

// assign data_o  = out_r[DATA_W:1];
// assign valid_o = out_r[0];
assign {data_o, valid_o} = out_r;

always_ff @(posedge clk_i, negedge arst_ni) begin
    if( !arst_ni ) begin
        skid_1 <= '0;
        skid_2 <= '0;
        out_r  <= '0;
    end else begin
        skid_1 <= { (~data_i), valid_i };
        skid_2 <= skid_1;
        out_r  <= skid_2;
    end
end

endmodule