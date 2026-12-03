module tb_Controller;

    bit[7:0] q[$];

    logic clk, rst, stall;
    logic cq_empty;
    logic [7:0] cmd;
    logic ras_busy, inp_busy;

    logic [2:0] w_c0, w_c1, w_c2;
    logic rd_cq, issue_triangle, qstall;

    logic [7:0] v0x, v0y; logic[7:0] v0a;
    logic [7:0] v1x, v1y; logic[7:0] v1a;
    logic [7:0] v2x, v2y; logic[7:0] v2a;

    Controller dut (.*);

    initial begin
        clk = 0;
        forever #1 clk = ~clk;
    end

    always @ (clk, rst, rd_cq)
        cq_empty = q.size() == 0;

    always @(posedge clk) begin
        if(rd_cq && !cq_empty)
            cmd <= q.pop_front();
        v0x <= w_c0[0] ? cmd : v0x; v1x <= w_c1[0] ? cmd : v1x; v2x <= w_c2[0] ? cmd : v2x;
        v0y <= w_c0[1] ? cmd : v0y; v1y <= w_c1[1] ? cmd : v1y; v2y <= w_c2[1] ? cmd : v2y;
        v0a <= w_c0[2] ? cmd : v0a; v1a <= w_c1[2] ? cmd : v1a; v2a <= w_c2[2] ? cmd : v2a;
    end

    initial begin

        $dumpfile("vcd/Controller.vcd");
        $dumpvars(0, tb_Controller);

        cmd = 'x;
        rst = 1;
        stall = 0;
        ras_busy = 0; inp_busy = 0;

        @(posedge clk);
        rst = 0;
        @(posedge clk);

        q.push_back(0);
        q.push_back(0);
        q.push_back(0);

        q.push_back(1);

        q.push_back(0);
        q.push_back(1);
        q.push_back(2);

        q.push_back(3);
        q.push_back(4);
        q.push_back(5);

        @(posedge clk);

        while(!qstall) @(posedge clk);

        @(posedge clk);
        @(posedge clk);
        @(posedge clk);


        q.push_back(6);
        q.push_back(7);
        q.push_back(8);
        @(posedge clk);

        while(!cq_empty) @(posedge clk);

        @(posedge clk);

        $finish();
    end

endmodule
