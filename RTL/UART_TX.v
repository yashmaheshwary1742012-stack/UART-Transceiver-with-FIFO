module UART_TX (
    input clk,
    input reset,
    input UART_tick,
    input FIFO_empty,
    input [7:0] in_FIFO,
    output reg TX_out,
    output reg TX_FIFO_read
);  

    parameter IS_FIFO_EMPTY =0, READ = 1, START_BIT = 2,BIT1 = 3, BIT2 = 4,BIT3 = 5, BIT4 = 6, BIT5 = 7, BIT6 = 8, BIT7 = 9, BIT8 = 10, STOP_BIT = 11,LOAD = 12;
    reg [3:0] state,next;
    reg [7:0] in ;

    always @(posedge clk) begin
        if(reset) begin 
            state <= IS_FIFO_EMPTY;
            in <= 8'b0;
        end
        else begin
            state <= next;

            if(state == LOAD)
               in <= in_FIFO;
        end
    end

    always @(*) begin
        case (state)
            IS_FIFO_EMPTY : next = FIFO_empty ? IS_FIFO_EMPTY : READ;
            READ : next = LOAD;
            LOAD: next = START_BIT;
            START_BIT : next = UART_tick ? BIT1 : START_BIT;
            BIT1 : next = UART_tick ? BIT2 : BIT1;
            BIT2 : next = UART_tick ? BIT3 : BIT2;
            BIT3 : next = UART_tick ? BIT4 : BIT3;
            BIT4 : next = UART_tick ? BIT5 : BIT4;
            BIT5 : next = UART_tick ? BIT6 : BIT5;
            BIT6 : next = UART_tick ? BIT7 : BIT6;
            BIT7 : next = UART_tick ? BIT8 : BIT7;
            BIT8 : next = UART_tick ? STOP_BIT : BIT8;
            STOP_BIT : next = UART_tick ? IS_FIFO_EMPTY : STOP_BIT;
        endcase
    end

    always @(*) begin

        // Default Outputs
        TX_out = 1'b1;          // UART idle
        TX_FIFO_read = 1'b0;

        case(state)
            IS_FIFO_EMPTY: begin
                TX_out = 1'b1;
            end
            READ: begin
                TX_out = 1'b1;
                TX_FIFO_read = 1'b1;
            end
            START_BIT: TX_out = 1'b0;
            BIT1: TX_out = in[0];
            BIT2: TX_out = in[1];
            BIT3: TX_out = in[2];
            BIT4: TX_out = in[3];
            BIT5: TX_out = in[4];
            BIT6: TX_out = in[5];
            BIT7: TX_out = in[6];
            BIT8: TX_out = in[7];
            STOP_BIT: TX_out = 1'b1;
            default: begin
                TX_out = 1'b1;
                TX_FIFO_read = 1'b0;
            end
        endcase
    end
endmodule