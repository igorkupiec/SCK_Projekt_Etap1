module datapath #(
    parameter K = 16,
    parameter M = 8
)(
    input  wire                 i_clk,
    input  wire                 i_rstn,
    input  wire [K-1:0]         i_ddata,
    input  wire [$clog2(M)-1:0] i_rd,
    input  wire [$clog2(M)-1:0] i_rs,
    input  wire [$clog2(M)-1:0] i_rt,
    input  wire [3:0]           i_oper,
    input  wire [K-1:0]         i_imm,
    input  wire [1:0]           i_isel,
    output wire signed [K-1:0]  o_result,
    output wire [5:0]           o_flag
);

wire [K-1:0] w_sdata;
wire [K-1:0] w_tdata;
reg  [K-1:0] w_arg0;
reg  [K-1:0] w_arg1;

regs #(
    .M(M),
    .N(K)
) u_regs (
    .i_clk   (i_clk),
    .i_rstn  (i_rstn),
    .i_rd    (i_rd),
    .i_rs    (i_rs),
    .i_rt    (i_rt),
    .i_ddata (i_ddata),
    .o_sdata (w_sdata),
    .o_tdata (w_tdata)
);

always @(*) begin
    case (i_isel)
        2'd0: begin
            w_arg0 = w_sdata;
            w_arg1 = w_tdata;
        end
        2'd1: begin
            w_arg0 = w_tdata;
            w_arg1 = w_sdata;
        end
        2'd2: begin
            w_arg0 = w_sdata;
            w_arg1 = i_imm;
        end
        2'd3: begin
            w_arg0 = i_imm;
            w_arg1 = w_tdata;
        end
        default: begin
            w_arg0 = {K{1'b0}};
            w_arg1 = {K{1'b0}};
        end
    endcase
end

alu #(
    .W(K)
) u_alu (
    .i_clk    (i_clk),
    .i_rstn   (i_rstn),
    .i_arg0   (w_arg0),
    .i_arg1   (w_arg1),
    .i_oper   (i_oper),
    .o_result (o_result),
    .o_flag   (o_flag)
);

endmodule
