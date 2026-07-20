`timescale 1ns/1ns

module top_module_tb;

reg clk = 0;
reg reset;
reg write_tx;
reg read_rx;
reg [7:0] tx_in;

wire [7:0] rx_out;

integer i;
integer errors = 0;

reg [7:0] test_data [0:7];

top_module dut(
    .clk(clk),
    .reset(reset),
    .write_tx(write_tx),
    .read_rx(read_rx),
    .tx_in(tx_in),
    .rx_out(rx_out)
);

always #10 clk = ~clk;

initial begin
    $dumpfile("top_module_tb.vcd");
    $dumpvars(0, top_module_tb);

    test_data[0] = 8'h55;
    test_data[1] = 8'hAA;
    test_data[2] = 8'h00;
    test_data[3] = 8'hFF;
    test_data[4] = 8'h3C;
    test_data[5] = 8'h81;
    test_data[6] = 8'h7E;
    test_data[7] = 8'h01;

    reset   = 1;
    write_tx = 0;
    read_rx  = 0;
    tx_in    = 8'h00;

    @(negedge clk);
    reset = 0;
    @(negedge clk);

    for (i = 0; i < 8; i = i + 1) begin
        @(negedge clk);
        tx_in    = test_data[i];
        write_tx = 1;

        @(negedge clk);
        write_tx = 0;

        while (dut.empty_rx == 1'b1)
            @(negedge clk);

        @(negedge clk);
        read_rx = 1;

        @(negedge clk);
        read_rx = 0;

        if (rx_out !== test_data[i])
            errors = errors + 1;
    end

    $finish;
end

endmodule