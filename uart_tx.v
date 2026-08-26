module uart_tx(
    input clk,
    input rst,
    input ready,
    input [7:0] data,
    input parity,
    output reg out
);
    parameter BAUD = 115200, CALC = (100000000/BAUD) - 1;
    localparam IDLE = 0, START = 1, DATA = 2, PARITY = 3, STOP = 4, DONE = 5;

    reg [28:0] count;

    reg [2:0] state, i;

    always@(posedge clk) begin
        if(!rst) begin
            state <= IDLE;
            out <= 0;
        end
        else begin
            case(state)
                IDLE : begin
                    count <= 0;
                    i <= 0;
                    state <= START;
                end
                START : begin
                    if(ready)begin
                        count <= count + 1;
                        out <= 0;
                        if (count == CALC) begin
                            state <= DATA;
                        end
                    end
                    else begin
                        state <= START;
                    end
                end
          
                DATA : begin
                    if (count == CALC) begin
                        i <= i+1;
                        count <= 0;
                    end
                    else begin
                        count <= count+1;
                        out <= data[i];
                        if(i==7)begin
                            state <= PARITY;
                            i <= 0;
                        end
                    end
                end
                PARITY : begin
                    if (count == CALC) begin
                        count <= 0;
                        state <= STOP;
                    end                    
                    else begin
                        count <= count+1;
                        out <= parity;
                    end 
                end
                STOP : begin
                    if (count == CALC) begin
                        state <= IDLE;
                        count <= 0;
                    end
                    else begin
                        out <= 1;
                        count <= count + 1;
                    end
                end
                default : state <= IDLE;
            endcase
        end
    end
endmodule
                


        