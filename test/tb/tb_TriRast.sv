`default_nettype none
`timescale 1ns/1ns

module tb_TriRast;

    localparam integer HalfPeriod = 1;

    localparam integer PosWidth = 8;
    localparam integer MinX = 0;
    localparam integer MinY = 0;
    localparam integer MaxX = 127;
    localparam integer MaxY = 127;

    localparam integer ColorBits = 4;

    logic t_clk, t_rst, t_start;
    logic signed [PosWidth-1:0] t_v0x, t_v0y;
    logic signed [PosWidth-1:0] t_v1x, t_v1y;
    logic signed [PosWidth-1:0] t_v2x, t_v2y;
    logic [PosWidth*2-1:0] t_d0, t_d1, t_d2;
    logic [PosWidth*2-1:0] t_w0, t_w1, t_w2, t_wt;
    logic [PosWidth-1:0] t_x, t_y;
    logic t_in_area, t_busy_ras;

    TriRast # (
        .PosWidth(PosWidth),
        .MinX(MinX),
        .MinY(MinY),
        .MaxX(MaxX),
        .MaxY(MaxY)
    ) ras (
        .clk(t_clk), .rst(t_rst), .start(t_start),
        .v0x(t_v0x), .v0y(t_v0y),
        .v1x(t_v1x), .v1y(t_v1y),
        .v2x(t_v2x), .v2y(t_v2y),
        .d0(t_d0), .d1(t_d1), .d2(t_d2),
        .w0(t_w0), .w1(t_w1), .w2(t_w2), .wt(t_wt),
        .x(t_x), .y(t_y),
        .in_area(t_in_area), .busy(t_busy_ras)
    );

    logic [ColorBits-1:0] t_a0, t_a1, t_a2, t_a;
    logic [PosWidth-1:0] t_py, t_px;
    logic t_busy_itp, t_valid;

    SushiInterp # (
        .XW(PosWidth),
        .SW(PosWidth*2),
        .CW(ColorBits)
    ) itp (
        .clk(t_clk), .rst(t_rst), .start(t_in_area), .stall(1'b0),
        .x(t_x), .y(t_y),
        .w0(t_w0), .w1(t_w1), .w2(t_w2), .wt(t_wt),
        .a0(t_a0), .a1(t_a1), .a2(t_a2),
        .a(t_a), .px(t_px), .py(t_py),
        .valid(t_valid), .busy(t_busy_itp)
    );

    bit [ColorBits-1:0] mem [MaxY][MaxX];

    initial begin
        t_clk = 0;
        forever #HalfPeriod t_clk = ~t_clk;
    end


    integer fd; integer i, j;
    initial begin
        $dumpfile("vcd/TriRast.vcd");
        $dumpvars(0, tb_TriRast);

        t_rst = 1'b1;
        t_v0x = 10;  t_v0y = 120;  t_a0 = 4'd0;
        t_v1x = 40; t_v1y = 10;  t_a1 = 4'd15;
        t_v2x = 120;  t_v2y = 90;  t_a2 = 4'h8;

        t_start = 1'b0;
        @(posedge t_clk);
        t_rst = 1'b0;
        t_start = 1'b1;
        @(posedge t_clk);
        t_start = 1'b0;
        while(t_busy_ras | t_busy_itp | t_valid) begin
            if(t_valid)
                mem[t_py][t_px] = t_a;
            @(posedge t_clk);
        end

        fd = $fopen("out.pgm", "w");

        $fwrite(fd, "P2\n%0d %0d\n%0d\n", MaxX-MinX, MaxY-MinY, (1<<ColorBits)-1);
        for(i = 0; i <= MaxY; i = i + 1) begin
           for(j = 0; j < MaxX; j = j + 1)
                $fwrite(fd, " %d", mem[i][j]);
            $fwrite(fd, "\n");
        end
        $fclose(fd);
        $finish;
    end
endmodule
