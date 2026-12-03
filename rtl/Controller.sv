module Controller (
    input clk, rst, stall,
    input cq_empty,
    input [7:0] cmd,
    input logic ras_busy, inp_busy,
    output logic [2:0] w_c0, w_c1, w_c2,
    output logic rd_cq, issue_triangle
);
    typedef enum bit[4:0] { FETCH = 0, DECODE, LDC0, LDC1, LDC2, LDCD } state_e;
    typedef enum bit[7:0] { NOP=0, PUSH=1  } cmd_e;

    state_e state;
    logic qstall;
    logic rd;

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
                LDC2: rd = (w_c2 == 3'b100) ? 0 : 1;
                default: rd = 0;
            endcase
        end
    end

    always_ff @( posedge clk or posedge rst ) begin
        if(rst) begin
            state <= FETCH;
            w_c0 <= 3'h0;
            w_c1 <= 3'h0;
            w_c2 <= 3'h0;
            issue_triangle <= 0;
        end else if(!stall && !qstall) begin
            unique case (state)
                FETCH: begin
                    if(!cq_empty) state <= DECODE;
                    w_c0 <= 3'h0;
                    w_c1 <= 3'h0;
                    w_c2 <= 3'h0;
                end
                DECODE: begin
                    if(cmd == PUSH) begin
                        w_c0 <= 3'b001;
                        state <= LDC0;
                    end else state <= FETCH;
                end
                LDC0: begin
                    if(w_c0 == 0) w_c0 <= 3'b001;
                    else if(w_c0 == 3'b100) begin
                        w_c0 <= 3'b000;
                        w_c1 <= 3'b001;
                        state <= LDC1;
                    end else w_c0 <= w_c0 << 1;
                end
                LDC1: begin
                    if(w_c1 == 0) w_c1 <= 3'b001;
                    else if(w_c1 == 3'b100) begin
                        w_c1 <= 3'b000;
                        w_c2 <= 3'b001;
                        state <= LDC2;
                    end else w_c1 <= w_c1 << 1;
                end
                LDC2: begin
                    if(w_c2 == 0) w_c2 <= 3'b001;
                    else if(w_c2 == 3'b100) begin
                        w_c2 <= 3'b000;
                        state <= LDCD;
                        issue_triangle <= 1;
                    end else w_c2 <= w_c2 << 1;
                end
                LDCD: begin
                    issue_triangle <= 0;
                    state <= FETCH;
                end
            endcase
        end else state <= state;
    end
endmodule
