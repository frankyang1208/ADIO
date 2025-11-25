module manipulate_led_io(
      output reg[15:0] io1, 
      output reg[15:0] io2,     
      output reg[15:0] led1,
      output reg[15:0] led2,
      output reg       rxb,
      output reg       rxsb,
      output reg       rdreq,
      
      input            b,
      input            sb,
      input            fifo_empty,
      input  [39:0]    idata,
      input            clk,
      input            conn
      );
           
reg [1:0]  state;
reg [39:0] prev_idata;
reg [39:0] buffer_data;

localparam 
        FS_IDLE       = 2'b00,
        FS_READ_REQ   = 2'b01,
        FS_READ_DATA  = 2'b10,
        FS_OUTPUT     = 2'b11;

initial begin
   state       = FS_IDLE;
   buffer_data = 36'h0;
   prev_idata  = 36'h0;
   led1        = 16'h0;
   led2        = 16'h0;
   io1         = 16'h0;
   io2         = 16'h0;
   rxb         = 1'b1;
   rxsb        = 1'b1;
   rdreq       = 1'b0;
end


always @(posedge clk) begin
    case(state)
        FS_READ_REQ: begin
            if (!fifo_empty) begin
                rdreq <= 1'b1;
                state <= FS_READ_DATA;
            end
            else begin
                state <= FS_READ_REQ;
            end
        end

        FS_READ_DATA: begin
            rdreq <= 1'b0;

            // Compare new data with previous one
            if (idata != prev_idata) begin
                buffer_data <= idata;
                prev_idata  <= idata;
                rxb         <= idata[33];
                rxsb        <= idata[32];
                state       <= FS_OUTPUT;
            end
            else begin
                // Same data, discard and go back to IDLE
                state <= FS_READ_REQ;
            end
        end

        FS_OUTPUT: begin
            // ---- Middle board (b) ----
            if (b == 0) begin // middle board is output
                if (rxb == 0) begin // sender is output
                    io1  <= 16'h0;
                    led1 <= 16'h0;
                end
                else begin // sender is input
                    if (conn) begin
                        io1  <= buffer_data[15:0];
                        led1 <= buffer_data[15:0];
                    end
                    else begin
                        io1  <= 16'h0;
                        led1 <= 16'h0;
                    end
                end
            end
            else begin // middle board is input
                io1  <= 16'h0;
                led1 <= 16'h0;
            end

            // ---- Top board (sb) ----
            if (sb == 0) begin // top board is output
                if (rxsb == 0) begin // sender is output
                    io2  <= 16'h0;
                    led2 <= 16'h0;
                end
                else begin // sender is input
                    if (conn) begin
                        io2  <= buffer_data[31:16];
                        led2 <= buffer_data[31:16];
                    end
                    else begin
                        io2  <= 16'h0;
                        led2 <= 16'h0;
                    end
                end
            end
            else begin // top board is input
                io2  <= 16'h0;
                led2 <= 16'h0;
            end

            // return to idle after output
            state <= FS_READ_REQ;
        end

        default: state <= FS_READ_REQ;
    endcase
end

endmodule
