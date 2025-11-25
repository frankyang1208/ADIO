module uarttx_frame_sender_repeat (
    input clk,
    input [35:0] fifo,      // 36-bit input data from FIFO
    input valid,            // indicates fifo data is valid

    output tx,
    output reg req          // request to load fifo data (1 clock pulse)
);

    reg [7:0] frame[0:6];   // 7-byte frame buffer
    reg [3:0] index = 0;    // index to current byte
    reg [7:0] current_byte;
    reg wrsig = 0;

    wire uart_idle;
    wire uart_tx;

    assign tx = uart_tx;

    uarttx uart (
        .clk(clk),
        .datain(current_byte),
        .wrsig(wrsig),
        .idle(uart_idle),
        .tx(uart_tx)
    );
	 
	 

    initial begin
        // Define the static 10-byte frame
        frame[0] = 8'h1A; // Start byte
        frame[1] = 8'h00;
        frame[2] = 8'h00;
        frame[3] = 8'h00;
        frame[4] = 8'h00;
        frame[5] = 8'h00;
        frame[6] = 8'h1C; // End byte
    end
    
	 reg [35:0] prev_fifo = 36'h0;
    reg [2:0] state = 0;
    reg [31:0] gap_counter = 0;
    localparam GAP_CYCLES = 5;  // 🕒 Adjusted: 1,000,000 cycles (20 ms @50 MHz)

    always @(posedge clk) begin
        case (state)
            0: begin
                req <= 0;
                if (valid) begin
                    req <= 1;       // request FIFO read (1 clk)
                    state <= 1;
                end
            end
				
				1: begin
				   req <= 0;
		         if (fifo != prev_fifo) begin
						 prev_fifo <= fifo;
						 state <= 2;
               end		
				
				end
            
            2: begin
                frame[0] <= 8'h1A; // Start byte
                frame[1] <= fifo[7:0];
                frame[2] <= fifo[15:8];
                frame[3] <= fifo[23:16];
                frame[4] <= fifo[31:24];
                frame[5] <= {4'b0000,fifo[35:32]};
                frame[6] <= 8'h1C; // End byte
                index <= 0;
                state <= 3;
            end
            
            3: begin
                if (!uart_idle) begin
                    current_byte <= frame[index];
                    wrsig <= 1;
                    state <= 4;
                end
            end

            4: begin
                wrsig <= 0;
                state <= 5;
            end

            5: begin
                if (uart_idle) begin
                    if (index == 6) begin
                        index <= 0;
                        gap_counter <= 0;
                        state <= 6; // go to inter-frame gap
                    end else begin
                        index <= index + 4'b1;
                        state <= 3;
                    end
                end
            end

            6: begin
                if (gap_counter < GAP_CYCLES) begin
                    gap_counter <= gap_counter + 1;
                end else begin
                    state <= 0; // send next frame
                end
            end

            default: state <= 0;
        endcase
    end

endmodule
