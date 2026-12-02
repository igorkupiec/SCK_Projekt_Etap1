module regs #(
    parameter M = 8,
    parameter N = 16
)(
    input  wire                 i_clk,
    input  wire                 i_rstn,
    input  wire [$clog2(M)-1:0] i_rd,
    input  wire [$clog2(M)-1:0] i_rs,
    input  wire [$clog2(M)-1:0] i_rt,
    input  wire [N-1:0]         i_ddata,
    output reg  [N-1:0]         o_sdata,
    output reg  [N-1:0]         o_tdata
);

reg [N-1:0] mem [0:M-1];
integer i;

always @(posedge i_clk or negedge i_rstn) begin
    if (!i_rstn) begin
        for (i = 0; i < M; i = i + 1) begin
            mem[i] <= {N{1'b0}};
        end
        o_sdata <= {N{1'b0}};
        o_tdata <= {N{1'b0}};
    end else begin
        if (i_rd != 0) begin
            mem[i_rd] <= i_ddata;
        end

        if (i_rs == 0)
            o_sdata <= {N{1'b0}};
        else
            o_sdata <= mem[i_rs];

        if (i_rt == 0)
            o_tdata <= {N{1'b0}};
        else
            o_tdata <= mem[i_rt];
    end
end

endmodule
