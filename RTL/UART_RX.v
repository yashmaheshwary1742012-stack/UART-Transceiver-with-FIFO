module UART_RX (
    input clk,
    input reset,
    input FIFO_full,
    input in,
    input RX_UART_tick,
    output reg RX_write,
    output reg [7:0] RX_out
);


    parameter IDLE = 0, START_BIT = 1, BIT1 = 2, BIT2 = 3, BIT3 = 4, BIT4 = 5, BIT5 = 6, BIT6 = 7, BIT7 = 8, BIT8 = 9, STOP_BIT = 10 , WRITE = 11;
    reg [3:0] counter, state , next;
    reg [7:0] out ;
    always @(posedge clk ) begin
        if(reset) begin
            RX_write <= 1'b0;
            state <= IDLE;
            counter <= 4'b0;
            out <= 8'b0;
        end
        else begin 
            if(state == IDLE || state == WRITE) state <= next;
            else begin
                    if(RX_UART_tick == 1'b1) begin
                    if(counter == 4'd15) begin
                        state <= next;
                        counter <= 4'd0;
                    end

                    else if(counter == 4'd7) begin
                        case (state)
                        BIT1 : out[0] <= in;
                        BIT2 : out[1] <= in;
                        BIT3 : out[2] <= in;
                        BIT4 : out[3] <= in;
                        BIT5 : out[4] <= in;
                        BIT6 : out[5] <= in;
                        BIT7 : out[6] <= in;
                        BIT8 : out[7] <= in;
                        endcase
                        counter <= counter + 1'b1;
                    end

                    else begin
                        counter <= counter + 1'b1;
                    end
                end
            end

            if(state == WRITE && !FIFO_full) begin 
                RX_out <= out;
                RX_write <= 1'b1;
            end
            else RX_write <= 1'b0;

        end
    end

    always@(*) begin
        
        case (state)
           IDLE : next = in ? IDLE : START_BIT;
           START_BIT : next = BIT1;
           BIT1 : next = BIT2;
           BIT2 : next = BIT3;
           BIT3 : next = BIT4;
           BIT4 : next = BIT5;
           BIT5 : next = BIT6;
           BIT6 : next = BIT7;
           BIT7 : next = BIT8;
           BIT8 : next = STOP_BIT;
           STOP_BIT : next = WRITE;
           WRITE : next = IDLE;  
        
        endcase
    end
endmodule