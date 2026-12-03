module Queue # (
    parameter integer W = 8,
    parameter integer D = 64
) (
    input clk, rst,
    input wr, rd,
    input [W-1:0] d_wr,
    output logic empty, full,
    output logic [W-1:0] d_rd
);

    localparam integer PtrW = 1+$clog2(D);
    logic [PtrW-1:0] p_rd, p_wr;
    logic [PtrW-2:0] rix, wix;
    logic rcy, wcy;
    bit [W-1:0] mem [D];

    assign {rcy, rix} = p_rd;
    assign {wcy, wix} = p_wr;

    assign empty = (rix == wix) && (rcy == wcy);
    assign full = (rix == wix) && (rcy != wcy);

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            p_rd <= {PtrW{1'b0}}; p_wr <= {PtrW{1'b0}};
            d_rd <= {W{1'b0}};
        end else begin
            if(rd & (!empty | wr)) begin
                d_rd <= empty ? d_wr : mem[rix];
                if(rix == D-1) p_rd <= {~rcy, {PtrW-1{1'b0}}};
                else p_rd <= p_rd + 1;
            end
            if(wr & (!full | rd)) begin
                mem[wix] <= d_wr;
                if(wix == D-1) p_wr <= {~wcy, {PtrW-1{1'b0}}};
                else p_wr <= p_wr + 1;
            end
        end
    end

endmodule
