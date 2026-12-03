module tb_Queue;

    localparam integer W = 8;

    logic t_clk, t_rst;
    logic t_wr, t_rd;
    logic [W-1:0] t_d_wr;
    logic t_empty, t_full;
    logic [W-1:0] t_d_rd;

    Queue # (
        .W(W),
        .D(3)
    ) dut (
        .clk(t_clk), .rst(t_rst),
        .wr(t_wr), .rd(t_rd),
        .d_wr(t_d_wr),
        .empty(t_empty), .full(t_full),
        .d_rd(t_d_rd)
    );

    initial begin
        t_clk = 0;
        forever #1 t_clk=~t_clk;
    end

    always @(posedge t_clk) begin
        t_d_wr <= $urandom();
    end

    initial begin
        $dumpfile("vcd/Queue.vcd");
        $dumpvars(0, tb_Queue);

        t_rst = 1;
        t_rd = 0;
        t_wr = 0;
        @(posedge t_clk);
        @(posedge t_clk);
        t_rst = 0;

        t_wr = 1;
        while(!t_full) begin
            $display("Pushing %x", t_d_wr);
            @(posedge t_clk);
        end
        $display("Full.");

        $display("Pushing %x while full.", t_d_wr);
        @(posedge t_clk);

        t_wr = 0;
        t_rd = 1;
        while(!t_empty) begin
            @(posedge t_clk);
            $display("Popped %x", t_d_rd);
        end
        $display("Empty.");

        @(posedge t_clk);
        $display("Popped %x while empty.", t_d_rd);

        t_wr = 1;
        $display("Push-popping %x while empty.", t_d_wr);
        @(posedge t_clk);
        $display("Push-popped %x while empty.", t_d_rd);

        t_rd = 0;

        while(!t_full) begin
            $display("Pushing %x", t_d_wr);
            @(posedge t_clk);
        end
        $display("Full.");

        t_rd = 1;
        $display("Push-popping %x while full.", t_d_wr);
        @(posedge t_clk);
        $display("Push-popped %x while full.", t_d_rd);

        t_wr = 0;
        t_rd = 1;
        while(!t_empty) begin
            @(posedge t_clk);
            $display("Popped %x", t_d_rd);
        end
        $display("Empty.");

        $finish;
    end

endmodule
