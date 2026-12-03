module tb_Imge;

    logic clk, rst, stall;
    logic cq_w;
    logic [7:0] cq_in;

    logic [7:0] px, py;
    logic [2:0] a;
    logic valid_pixel;
    logic ras_busy, inp_busy, cq_empty, cq_full;

    bit [2:0] disp_buf [128][128];

    Imge dut(.*);

    initial begin
        clk = 0;
        forever #1 clk = ~clk;
    end

    always @(posedge clk) begin
        if(valid_pixel) disp_buf[py][px] <= a;
    end


    int fd, i, j;
    initial begin

        $dumpfile("vcd/Imge.vcd");
        $dumpvars(0, tb_Imge);

        rst = 1;
        stall = 0;
        cq_w = 0;
        cq_in = 8'h00;
        @(posedge clk);
        rst = 0;
        cq_w = 1;
        cq_in = 8'h00;  @(posedge clk);

        cq_in = 8'h01;  @(posedge clk);

        cq_in = 8'd64;  @(posedge clk);
        cq_in = 8'd109; @(posedge clk);
        cq_in = 8'd07;  @(posedge clk);

        cq_in = 8'd12;  @(posedge clk);
        cq_in = 8'd19;  @(posedge clk);
        cq_in = 8'd04;  @(posedge clk);

        cq_in = 8'd116;  @(posedge clk);
        cq_in = 8'd19;  @(posedge clk);
        cq_in = 8'd01;  @(posedge clk);


        cq_w = 0;
        while(!ras_busy) @(posedge clk);
        while(ras_busy | inp_busy) @(posedge clk);

        $dumpoff;

        fd = $fopen("imge.pgm");
        $fwrite(fd, "P2\n128 128\n7\n");
        for(i = 0; i < 128; i++) begin
            for(j = 0; j < 128; j++)
                $fwrite(fd, " %0d", disp_buf[127-i][j]);
            $fwrite(fd, "\n");
        end

        $finish;

    end

endmodule
