module FIFO (
    input clk,
    input reset,
    input [7:0] in,
    input read,
    input write,
    output reg [7:0] out,
    output empty,
    output full
);

    reg [7:0] memory [15:0];
reg [3:0] read_ptr, write_ptr;

always @(posedge clk) begin

    if(reset) begin
        read_ptr  <= 0;
        write_ptr <= 0;
        out <= 0;
    end

    else begin

        case({read,write})

        2'b10:
            if(!empty) begin
                out <= memory[read_ptr];
                read_ptr <= read_ptr + 1'b1;
            end

        2'b01:
            if(!full) begin
                memory[write_ptr] <= in;
                write_ptr <= write_ptr + 1'b1;
            end

        2'b11:
            if(!empty && !full) begin
                out <= memory[read_ptr];
                memory[write_ptr] <= in;

                read_ptr <= read_ptr + 1'b1;
                write_ptr <= write_ptr + 1'b1;
            end

        endcase

    end

end

assign empty = (read_ptr == write_ptr);
assign full  = ((write_ptr + 1'b1) == read_ptr);

endmodule