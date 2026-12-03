module TriRast # (
    parameter integer PosWidth = 8,
    parameter integer MinX = 0,
    parameter integer MinY = 0,
    parameter integer MaxX = 127,
    parameter integer MaxY = 127
) (
    input clk, rst, start,
    input signed [PosWidth-1:0] v0x, v0y,
    input signed [PosWidth-1:0] v1x, v1y,
    input signed [PosWidth-1:0] v2x, v2y,

    output logic [PosWidth*2-1:0] w0, w1, w2, wt,
    output logic [PosWidth-1:0] x, y,
    output logic in_area, busy
);

    typedef enum {
        IDLE, DRAW
    } state_e;

    state_e state;
    assign busy = state != IDLE;

    logic signed [PosWidth-1:0] minx, miny;
    logic signed [PosWidth-1:0] maxx, maxy;
    logic [PosWidth*2-1:0] sw0, sw1, sw2;
    logic [PosWidth*2-1:0] cx0, cx1, cx2;
    logic [PosWidth*2-1:0] cy0, cy1, cy2;

    always_comb begin : b_bbox
        minx = v0x;
        if(v1x < minx) minx = v1x;
        if(v2x < minx) minx = v2x;
        if(minx < MinX) minx = MinX;

        maxx = v0x;
        if(v1x > maxx) maxx = v1x;
        if(v2x > maxx) maxx = v2x;
        if(maxx > MaxX) maxx = MaxX;

        miny = v0y;
        if(v1y < miny) miny = v1y;
        if(v2y < miny) miny = v2y;
        if(miny < MinY) miny = MinY;

        maxy = v0y;
        if(v1y > maxy) maxy = v1y;
        if(v2y > maxy) maxy = v2y;
        if(maxy > MaxY) maxy = MaxY;
    end

    assign in_area = ~w0[PosWidth*2-1] & ~w1[PosWidth*2-1] & ~w2[PosWidth*2-1];
    logic entered;

    always_ff @(posedge clk or posedge rst) begin
        if(rst) begin
            state <= IDLE;
            x <= 0;
            y <= 0;
            w0 <= -1;
            w1 <= -1;
            w2 <= -1;
            entered <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if(start) begin
                        wt <= (v1x-v0x)*(v2y-v0y)-(v1y-v0y)*(v2x-v0x);
                        w0 <= (v2x-v1x)*(miny-v1y)-(v2y-v1y)*(minx-v1x);
                        w1 <= (v0x-v2x)*(miny-v2y)-(v0y-v2y)*(minx-v2x);
                        w2 <= (v1x-v0x)*(miny-v0y)-(v1y-v0y)*(minx-v0x);
                        cx0 <= -(v2y-v1y);  cy0 <= (v2x-v1x);
                        cx1 <= -(v0y-v2y);  cy1 <= (v0x-v2x);
                        cx2 <= -(v1y-v0y);  cy2 <= (v1x-v0x);
                        x <= minx; y <= miny;
                        entered <= 1'b0;
                        state <= DRAW;
                    end
                end
                DRAW: begin
                    if((x < maxx) && (~entered | in_area)) begin
                        if(x == minx) begin
                            sw0 <= w0 + cy0;
                            sw1 <= w1 + cy1;
                            sw2 <= w2 + cy2;
                        end
                        x <= x + 1;
                        w0 <= w0 + cx0;
                        w1 <= w1 + cx1;
                        w2 <= w2 + cx2;
                        entered <= in_area;
                    end else if(y < maxy) begin
                        x <= minx;
                        y <= y + 1;
                        w0 <= sw0;
                        w1 <= sw1;
                        w2 <= sw2;
                        entered <= 1'b0;
                    end else state <= IDLE;
                end default state <= IDLE;
            endcase
        end
    end

endmodule
