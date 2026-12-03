module Controller (
    input clk, rst, stall,
    input cq_empty,
    input [7:0] cmd,
    input logic ras_busy, inp_busy,
    output logic [2:0] w_c0, w_c1, w_c2,
    output logic rd_cq, issue_triangle, qstall
);
    typedef enum bit[4:0] { FETCH = 0, DECODE, LDC0, LDC1, LDC2, LDCD } state_e;
    typedef enum bit[7:0] { NOP=0, PUSH=1  } cmd_e;


    logic stalling;
    assign stalling = qstall | stall;

    state_e state;
    logic rd;
    logic [2:0] wc0, wc1, wc2;
    assign w_c0 = wc0 & {3{~stalling}};
    assign w_c1 = wc1 & {3{~stalling}};
    assign w_c2 = wc2 & {3{~stalling}};

    assign qstall = rd_cq && cq_empty;
    assign rd_cq = rd & !stall;

    always_comb begin
        if(rst) rd = 0;
        else begin
            case (state)
                FETCH: rd = 1;
                DECODE: rd = (cmd == PUSH) ? 1 : 0;
                LDC0: rd = 1;
                LDC1: rd = 1;
                LDC2: rd = (wc2 == 3'b100) ? 0 : 1;
                default: rd = 0;
            endcase
        end
    end

    always_ff @( posedge clk or posedge rst ) begin
        if(rst) begin
            state <= FETCH;
            wc0 <= 3'h0;
            wc1 <= 3'h0;
            wc2 <= 3'h0;
            issue_triangle <= 0;
        end else if(!stalling) begin
            unique case (state)
                FETCH: begin
                    if(!cq_empty) state <= DECODE;
                    wc0 <= 3'h0;
                    wc1 <= 3'h0;
                    wc2 <= 3'h0;
                end
                DECODE: begin
                    if(cmd == PUSH) begin
                        wc0 <= 3'b001;
                        state <= LDC0;
                    end else state <= FETCH;
                end
                LDC0: begin
                    if(wc0 == 0) wc0 <= 3'b001;
                    else if(wc0 == 3'b100) begin
                        wc0 <= 3'b000;
                        wc1 <= 3'b001;
                        state <= LDC1;
                    end else wc0 <= wc0 << 1;
                end
                LDC1: begin
                    if(wc1 == 0) wc1 <= 3'b001;
                    else if(wc1 == 3'b100) begin
                        wc1 <= 3'b000;
                        wc2 <= 3'b001;
                        state <= LDC2;
                    end else wc1 <= wc1 << 1;
                end
                LDC2: begin
                    if(wc2 == 0) wc2 <= 3'b001;
                    else if(wc2 == 3'b100) begin
                        wc2 <= 3'b000;
                        state <= LDCD;
                        issue_triangle <= 1;
                    end else wc2 <= wc2 << 1;
                end
                LDCD: begin
                    issue_triangle <= 0;
                    state <= FETCH;
                end
            endcase
        end else state <= state;
    end
endmodule
