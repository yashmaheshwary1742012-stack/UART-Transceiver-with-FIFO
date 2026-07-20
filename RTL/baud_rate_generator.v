module baud_rate_generator (
    input clk,
    input reset,
    output UART_tick,
    output RX_UART_tick
);

    reg UART_flag,RX_flag;
    reg [15:0] UART_counter;
    reg [8:0] RX_FIFO_counter;

    always @(posedge clk) begin
        if(reset) begin
            UART_counter <= 16'b0;
            RX_FIFO_counter <= 9'b0;
            UART_flag <= 1'b0;
            RX_flag <= 1'b0;
        end

        else begin
            if(UART_counter == 16'd5207) begin
                UART_counter <= 16'b0;
                UART_flag <=1'b1;
            end
            else UART_counter <= UART_counter + 1'b1;
            if(UART_flag == 1'b1) UART_flag <= 1'b0;


            if(RX_FIFO_counter == 9'd326)begin
                RX_FIFO_counter <= 9'd0;
                RX_flag <= 1'b1;
            end
            else RX_FIFO_counter <= RX_FIFO_counter + 1'b1;
            if(RX_flag == 1'b1) RX_flag <= 1'b0;
        end
    end

    assign UART_tick = UART_flag;
    assign RX_UART_tick = RX_flag;
    
endmodule