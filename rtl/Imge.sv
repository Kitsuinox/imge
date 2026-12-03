module Imge(
    input clk, rst, stall,
    input cq_w,
    input [7:0] cq_in,
    output logic [7:0] px, py,
    output logic [2:0] a,
    output logic valid_pixel,
    output logic ras_busy, inp_busy, cq_empty, cq_full
);

    logic cq_r;
    logic [7:0] cq_out;

    Queue # (.W(8), .D(16)) cq (
        .*, .wr(cq_w), .rd(cq_r),
        .d_wr(cq_in), .empty(cq_empty),
        .full(cq_full), .d_rd(cq_out)
    );

    logic [2:0] w_c0, w_c1, w_c2;
    logic issue, con_stalling;

    Controller con (
        .*, .cmd(cq_out), .rd_cq(cq_r),
        .issue_triangle(issue),
        .qstall(con_stalling)
    );

    logic [7:0] v0x, v0y; logic [2:0] a0;
    logic [7:0] v1x, v1y; logic [2:0] a1;
    logic [7:0] v2x, v2y; logic [2:0] a2;
    logic [15:0] w0, w1, w2, wt;
    logic [7:0] x, y;
    logic inp_start;

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            v0x <= 0; v0y <= 0; a0 <= 0;
            v1x <= 0; v1y <= 0; a1 <= 0;
            v2x <= 0; v2y <= 0; a2 <= 0;
        end else begin
            if(w_c0[0]) v0x <= cq_out;
            if(w_c0[1]) v0y <= cq_out;
            if(w_c0[2]) a0  <= cq_out;
            if(w_c1[0]) v1x <= cq_out;
            if(w_c1[1]) v1y <= cq_out;
            if(w_c1[2]) a1  <= cq_out;
            if(w_c2[0]) v2x <= cq_out;
            if(w_c2[1]) v2y <= cq_out;
            if(w_c2[2]) a2  <= cq_out;
        end
    end

    TriRast # () ras (
        .*, .start(issue),
        .in_area(inp_start),
        .busy(ras_busy)
    );

    SushiInterp # () inp (
        .*, .start(inp_start),
        .valid(valid_pixel),
        .busy(inp_busy)
    );

endmodule
