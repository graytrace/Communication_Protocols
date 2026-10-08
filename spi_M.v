module spi_M(
    input clk,
    input rst,
    input cpol,
    input cpha,
    input [7:0]tx_data,
    input d_ready,
    input miso,
    output reg sclk,
    output reg [7:0]rx_data,
    output reg mosi,
    output reg cs,
    output reg done
);
    parameter FREQ = 100000000, CALC = (FREQ/10000000) - 1;
    localparam IDLE = 0, START = 1, DATA = 2, DONE = 3;
    reg [3:0] count;
    reg [2:0] state, i;
    reg sclk_prev;

    always @ (posedge clk) begin
        if(!rst) begin
            count <= 0;
            state <= IDLE;
            cs <= 1;
            if(cpol) begin
                sclk <= 1;
                sclk_prev <= 1;
            end
            else begin 
                sclk <= 0;
                sclk_prev <= 0;
            end
        end
        else begin
            if(d_ready & (state == DATA)) begin
                sclk_prev <= sclk;
                if(count<CALC)
                    count <= count + 1;
                else begin
                    count <= 0;
                    sclk <= ~sclk;
                end
            end
            else begin
                count <= 0;
            end
        end
    end  
    always @ (posedge clk) begin 
        case(state)
            IDLE : begin
                i <= 7;
                if(d_ready)begin
                    state <= START;
                    cs <= 0;
                end
                done <= 0;
            end
            START : begin
                state <= DATA;
                if({cpol,cpha} == 2'b00 || {cpol,cpha} == 2'b10) begin
                    mosi <= tx_data[i];
                end
            end
            DATA : begin
                case({cpol,cpha})
                    2'b00: begin
                        if(~sclk_prev & sclk) begin
                            rx_data[i] <= miso;
                        end
                        else if((sclk_prev & ~sclk)) begin
                            if(i==0) begin
                                state <= DONE;
                            end
                            else begin
                                mosi <= tx_data[i-1];
                                i <= i - 1;
                            end
                        end
                    end
                    2'b01: begin
                        if(~sclk_prev & sclk) begin
                            mosi <= tx_data[i];
                        end
                        else if(sclk_prev & ~sclk) begin
                            rx_data[i] <= miso;
                            if(i==0) begin
                                state <= DONE;
                            end
                            else begin
                                i <= i - 1;
                            end
                        end
                    end
                    2'b10: begin
                        if(sclk_prev & ~sclk) begin
                            rx_data[i] <= miso;
                        end
                        else if((~sclk_prev & sclk)) begin
                            if(i==0) begin
                                state <= DONE;
                            end
                            else begin
                                mosi <= tx_data[i-1];
                                i <= i - 1;
                            end
                        end
                    end
                    2'b11: begin
                        if(sclk_prev & ~sclk) begin
                            mosi <= tx_data[i];
                        end
                        else if(~sclk_prev & sclk) begin
                            rx_data[i] <= miso;
                            if(i==0) begin
                                state <= DONE;
                            end
                            else begin
                                i <= i - 1;
                            end
                        end
                    end
                endcase
            end
            DONE : begin
                done <= 1;
                cs <= 1;
                state <= IDLE;
            end
        endcase
    end
endmodule