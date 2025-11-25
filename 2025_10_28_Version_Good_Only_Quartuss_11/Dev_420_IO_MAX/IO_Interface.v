module IO_Interface(
    input        clk,           // system clock
    input        b,             // direction control: 1=output, 0=input
    input [15:0] rx_io_data,    // data to write to IO when output
    inout [15:0] IO,            // bidirectional IO pins
    output reg [15:0] indata,   // data read from IO when input
    output reg [15:0] LED       // LED output mirrors IO
);

// Internal tri-state buffer control
reg [15:0] io_out;
reg [15:0] io_dir;

// Assign IO bus based on direction
assign IO = (b == 1'b1) ? io_out : 16'bz;

// Sequential logic for IO operations
always @(posedge clk) begin
    if (b) begin
        // Output mode
        io_out <= rx_io_data;
    end else begin
        // Input mode
        indata <= IO;
    end
end

// LED mirrors current IO value (whether input or output)
always @(posedge clk) begin
    if (b) 
        LED <= IO;
	 else   
	     LED <= ~IO;
end

endmodule
