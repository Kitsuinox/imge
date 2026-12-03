module SushiInterp # (
    parameter integer XW = 8,
    parameter integer SW = 16,
    parameter integer CW = 3
) (
    input clk, rst, start, stall,
    input [XW-1:0] x, y,
    input [SW-1:0] w0, w1, w2, wt,
    input [CW-1:0] a0, a1, a2,
    output logic [CW-1:0] a,
    output [XW-1:0] px, py,
    output logic valid, busy
);

    logic [XW-1:0] pl_x [CW+1];
    logic [XW-1:0] pl_y [CW+1];
    logic [SW+CW-1:0] pl_was [CW+1];
    logic [SW+CW-2:0] pl_wt [CW+1];
    logic [CW:0] pl_a [CW+1];
    logic [CW:0] pl_busy ;

    assign valid = pl_busy[CW];
    assign busy = |pl_busy[CW-1:0];
    assign px = pl_x[CW];
    assign py = pl_y[CW];
    assign a = pl_a[CW];

    genvar ix;
    generate
        for(ix = 0; ix <= CW; ix++) begin: gen_pl_stages
            if(ix == 0) begin: gen_ix_0
                always @(posedge clk or posedge rst) begin
                    if(rst) begin
                        pl_busy[ix] <= 0;
                        pl_x[ix] <= 0;
                        pl_y[ix] <= 0;
                        pl_was[ix] <= 0;
                        pl_wt[ix] <= 0;
                        pl_a[ix] <= 0;
                    end else if(!stall) begin
                        if(start) begin
                            pl_x[ix] <= x;
                            pl_y[ix] <= y;
                            pl_was[ix] <= w0*a0+w1*a1+w2*a2;
                            pl_wt[ix] <= wt << (CW-1);
                        end
                        pl_a[ix] <= {CW{1'b0}};
                        pl_busy[ix] <= start;
                    end
                end
            end else begin: gen_others
                always @(posedge clk or posedge rst) begin
                    if(rst) begin
                        pl_busy[ix] <= 0;
                        pl_x[ix] <= 0;
                        pl_y[ix] <= 0;
                        pl_was[ix] <= 0;
                        pl_wt[ix] <= 0;
                        pl_a[ix] <= 0;
                    end else if(!stall) begin
                        pl_x[ix] <= pl_x[ix-1];
                        pl_y[ix] <= pl_y[ix-1];
                        pl_was[ix] <= pl_was[ix-1] >= pl_wt[ix-1]
                            ? pl_was[ix-1] - pl_wt[ix-1]
                            : pl_was[ix-1];
                        pl_wt[ix] <= (pl_wt[ix-1] >> 1);
                        pl_busy[ix] <= pl_busy[ix-1];
                        pl_a[ix] <= pl_a[ix-1] | ((pl_was[ix-1] >= pl_wt[ix-1]) << (CW-ix));
                    end
                end
            end
        end
    endgenerate

endmodule
