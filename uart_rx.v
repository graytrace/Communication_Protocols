module uart_rx(
    input clk,
    input rst,
    input in,
    output reg [7:0] data,
    output parity_check,
    output reg done
);
    parameter BAUD = 115200, FREQ = 100000000 CALC = (FREQ/BAUD) - 1;
    localparam IDLE = 0, START = 1, WAIT = 2, DATA = 3, PARITY = 4, STOP = 5, DONE = 6;

    reg [28:0] count;

    reg [2:0] state, i;
    reg parity;

    assign parity_check = (^data)^parity;

    always@(posedge clk) begin
        if(!rst) begin
            done <= 0;
            state <= IDLE;
        end
        else begin
            case(state)
                IDLE : begin
                    done <= 0;
                    count <= 0;
                    i <= 0;
                    state <= START;
                end
                START : begin
                    if(!in)begin
                        state <= WAIT;
                    end
                    else begin
                        state <= START;
                    end
                end
                WAIT : begin
                    if (count == CALC/2) begin
                        count <= 0;
                        state <= DATA;
                    end
                    else begin
                        count <= count+1;
                    end
                end                
                DATA : begin
                    if ((count == CALC)&&(i<8)) begin
                        data[i] <= in;
                        count <= 0;
                        i <= i+1;
                        if(i==7) begin
                            state <= PARITY;
                        end
                    end
                    else begin
                        count <= count+1;
                    end
                end
                PARITY : begin
                    if (count == CALC) begin
                        parity <= in;
                        count <= 0;
                        i <= 0;
                        state <= STOP;
                    end                    
                    else begin
                        count <= count+1;
                    end 
                end
                STOP : begin
                    if ((count == CALC)&&in) begin
                        state <= DONE;
                        count <= 0;
                    end
                    else if((count==CALC)&&(!in))begin
                        count <= 0;
                        state <= IDLE;
                    end
                    else begin
                        count <= count +1;
                    end
                end
                DONE : begin
                    done <= 1;
                    state <= IDLE;
                end
                default : state <= IDLE;
            endcase
        end
    end
endmodule
                


        