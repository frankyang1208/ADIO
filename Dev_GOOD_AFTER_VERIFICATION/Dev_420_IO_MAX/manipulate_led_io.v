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
      input  [35:0]    idata,
	  input            clk,
	  input            conn
	    
	    );
           
             
reg [1:0]  state;
reg [31:0] buffer_data;

localparam 
        FS_IDLE             = 2'b00,
        FS_READ_REQ         = 2'b01,
		FS_READ_DATA        = 2'b10,
        FS_OUTPUT           = 2'b11;

initial
begin
   state       = FS_READ_REQ;
   
   buffer_data = 32'h0;
   led1        = 16'h0;
   led2        = 16'h0;
   io1         = 16'h0;
   io2         = 16'h0;
    
   rxb         = 1'b1;
   rxsb        = 1'b1;
end


always @(posedge clk) 
begin
    case(state)
        FS_READ_REQ: begin
			if (!fifo_empty) begin
		        rdreq  <= 1'b1;
		        state  <= FS_READ_DATA;
		    end
            else begin
     	    	state <= FS_READ_REQ;
		    end
        end
			
		FS_READ_DATA: begin
		    rdreq             <= 1'b0;
		    buffer_data[31:0] <= idata[31:0];   
            rxb               <= idata[33];
            rxsb              <= idata[32];
		    state             <= FS_OUTPUT;
		end
			
        FS_OUTPUT: begin
		    if (b == 0)  begin //The daughter main board(middle board) is output.
                //if (rxb == 0) begin//the sender middle board type: Output(0)
                //    io1[15:0]  <= 16'h0;
                //    led1[15:0] <= 16'h0;
                //end
                //else if (rxb == 1) begin //the sender middle board type: Input(1)
                    if (conn) begin
                        io1[15:0]  <= buffer_data[15:0];
                        led1[15:0] <= buffer_data[15:0];
                    end
                    else begin
                        io1[15:0]  <= 16'h0;
                        led1[15:0] <= 16'h0;
                    end
                //end
            end
            else if (b == 1) begin //The daughter main board(middle board) is input, so can not set it, only can read it
                io1[15:0]  <= 16'h0;
                led1[15:0] <= 16'h0; 
            end
                
                
            if (sb == 0) begin   //The second daughter board(top board) is output.
                //if (rxsb == 0) begin  //the sender middle board type: Output(0), so ignore the received data
                //    io2[15:0]  <=  16'h0;
                //    led2[15:0] <=  16'h0;
                //end
                //else begin   //the sender top board type: Input(1), so sync the received data
                    if (conn) begin
                       io2[15:0]  <= buffer_data[31:16];
                       led2[15:0] <= buffer_data[31:16];
                    end
                    else begin //lost connection, clear all
                       io2[15:0]  <= 16'h0;
                       led2[15:0] <= 16'h0;
                    end
                //end
            end
            else if (sb == 1) begin  //The second daughter board(top board) is input. can not sync the received data
                io2[15:0]  <= 16'h0;
                led2[15:0] <= 16'h0;
            end    
            
            state <= FS_READ_REQ;
        end
	endcase	  
end

endmodule                     
