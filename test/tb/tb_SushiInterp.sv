module tb_SushiInterp;

    localparam integer PosWidth = 4;
    localparam integer SWidth = 4;
    localparam integer CWidth = 4;


    logic t_clk, t_rst, t_start, t_stall;
    logic [PosWidth-1:0] t_x, t_y;
    logic [SWidth-1:0] t_w0, t_w1, t_w2, t_wt;
    logic [CWidth-1:0] t_a0, t_a1, t_a2, t_a;
    logic t_valid, t_busy;

    SushiInterp # (
        .XW(PosWidth),
        .SW(SWidth),
        .CW(CWidth)
    ) dut (
        .clk(t_clk), .rst(t_rst), .start(t_start), .stall(t_stall),
        .x(t_x), .y(t_y),
        .w0(t_w0), .w1(t_w1), .w2(t_w2), .wt(t_wt),
        .a0(t_a0), .a1(t_a1), .a2(t_a2),
        .a(t_a),
        .valid(t_valid), .busy(t_busy)
    );

    initial begin
        t_clk = 0;
        forever #1 t_clk = ~t_clk;
    end

    initial begin
        $dumpfile("vcd/SushiInterp.vcd");
        $dumpvars(0, tb_SushiInterp);
        t_rst = 1;
        t_stall = 0;
        t_start = 0;
        @(posedge t_clk);
        t_rst = 0;
        t_x = 4'hE; t_y = 4'hC;
        t_w0 = 4'd5; t_w1 = 4'd0; t_w2 = 4'd0;
        t_a0 = 4'd9; t_a1 = 4'd3; t_a2 = 4'd5;
        t_wt = t_w0 + t_w1 + t_w2;
        t_start = 1;
        @(posedge t_clk);
        t_x = 4'hE; t_y = 4'h6;
        t_w0 = 4'd0; t_w1 = 4'd5; t_w2 = 4'd0;
        t_a0 = 4'd9; t_a1 = 4'd3; t_a2 = 4'd5;
        t_wt = t_w0 + t_w1 + t_w2;
        @(posedge t_clk);
        t_x = 4'h9; t_y = 4'h8;
        t_w0 = 4'd0; t_w1 = 4'd0; t_w2 = 4'd5;
        t_a0 = 4'd9; t_a1 = 4'd3; t_a2 = 4'd5;
        t_wt = t_w0 + t_w1 + t_w2;
        @(posedge t_clk);
        t_start = 0;
        while(t_busy) @(posedge t_clk);
        $finish;
    end

endmodule
