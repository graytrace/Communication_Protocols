module spi_S(
    input clk,
    input rst,
    input sclk,
    input mosi,
    input cs,
    input [7:0]tx_data,
    input cpha,
    input cpol,
    output reg miso,
    output reg [7:0]rx_data,
    output reg done
);
    parameter FREQ = 100000000;
    localparam IDLE = 0, START = 1, DATA = 2, DONE = 3;
    reg [2:0] state, i;
    reg sclk_prev;
    always @ (posedge clk) begin 
        sclk_prev <= sclk;
        if(!rst) begin
            state <= IDLE;
            i <= 7;
            miso <= 0;
            rx_data <= 8'b0;
            done <= 0;
        end
        else begin
            case(state)
                IDLE : begin
                    i <= 7;
                    if(~cs)begin
                        state <= START;
                    end
                    done <= 0;
                end
                START : begin
                    state <= DATA;
                    if({cpol,cpha} == 2'b00 || {cpol,cpha} == 2'b10) begin
                        miso <= tx_data[i];
                    end
                end
                DATA : begin
                    if(cs) begin
                        state <= IDLE;
                    end
                    else begin
                        case({cpol,cpha})
                            2'b00: begin
                                if(~sclk_prev & sclk) begin
                                    rx_data[i] <= mosi;
                                end
                                else if((sclk_prev & ~sclk)) begin
                                    
                                    if(i==0) begin
                                        state <= DONE;
                                    end
                                    else begin
                                        miso <= tx_data[i-1];
                                        i <= i - 1;
                                    end
                                end
                            end
                            2'b01: begin
                                if(~sclk_prev & sclk) begin
                                    miso <= tx_data[i];
                                end
                                else if(sclk_prev & ~sclk) begin
                                    rx_data[i] <= mosi;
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
                                    rx_data[i] <= mosi;
                                end
                                else if((~sclk_prev & sclk)) begin
                                    
                                    if(i==0) begin
                                        state <= DONE;
                                    end
                                    else begin
                                        miso <= tx_data[i-1];
                                        i <= i - 1;
                                    end
                                end
                            end
                            2'b11: begin
                                if(sclk_prev & ~sclk) begin
                                    miso <= tx_data[i];                            
                                end
                                else if(~sclk_prev & sclk) begin
                                    rx_data[i] <= mosi;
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
                end
                DONE : begin
                    if(cs) begin
                        state <= IDLE;
                    end
                    done <= 1;
                end
            endcase
        end
    end

endmodule