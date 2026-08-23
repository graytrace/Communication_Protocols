module uart_tx(
    input clk,
    input rst,
    input in,
    input reg [31:0] b_rate,
    output done
);

always@(posedge clk) begin
    if(!rst) begin
        