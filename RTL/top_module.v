module top_module (
    input clk,
    input reset,
    input write_tx,
    input read_rx,
    input [7:0] tx_in,
    output [7:0] rx_out
);

    wire empty_tx,full_tx;
    wire [7:0] out_FIFO_tx;
      wire empty_rx,full_rx;
      wire TX_out,TX_FIFO_read;

    FIFO TX_FIFO (
        .clk(clk),
        .reset(reset),
        .in(tx_in),
        .write(write_tx),
        .read(TX_FIFO_read),
        .out(out_FIFO_tx),
        .empty(empty_tx),
        .full(full_tx)
    );

    wire UART_tick,RX_UART_tick;

    baud_rate_generator BAUD_GENERATOR(
        .clk(clk),
        .reset(reset),
        .UART_tick(UART_tick),
        .RX_UART_tick(RX_UART_tick)
    );

    UART_TX uartTX(
        .clk(clk),
        .reset(reset),
        .UART_tick(UART_tick),
        .FIFO_empty(empty_tx),
        .in_FIFO(out_FIFO_tx),
        .TX_out(TX_out),
        .TX_FIFO_read(TX_FIFO_read)
);  

    wire write_RX_FIFO;
    wire [7:0] out_FIFO_rx;

    UART_RX uartRX (
    .clk(clk),
    .reset(reset),
    .FIFO_full(full_rx),
    .in(TX_out),
    .RX_UART_tick(RX_UART_tick),
    .RX_write(write_RX_FIFO),
    .RX_out(out_FIFO_rx)
);

  
    

    FIFO RX_FIFO (
        .clk(clk),
        .reset(reset),
        .in(out_FIFO_rx),
        .write(write_RX_FIFO),
        .read(read_rx),
        .out(rx_out),
        .empty(empty_rx),
        .full(full_rx)
    );


    
endmodule