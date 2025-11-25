module scan_io_data(
            output reg [39:0] fifo_data,
			output reg        wreq,
            input b,
            input sb,
            input [31:0] data,
            input clk,
            input fifo_full
            );  

           
reg [31:0] prev_fifo = 31'h0;
reg [31:0] temp_fifo = 31'h0;
reg [2:0]  state = 0;

localparam
        SM_SCAN      =  3'b001, 
        SM_WRITE_REQ =  3'b010,
        SM_WRITE     =  3'b100;


initial begin
        // define static frame bytes
        wreq       = 1'b0; // Start byte
        fifo_data  = 36'h0;
        state      = SM_SCAN;
        prev_fifo  = 31'h0;
        temp_fifo  = 31'h0;
    end
    

always @(posedge clk)  
begin
    case (state)
        SM_SCAN: begin
            wreq <= 0;
            if (b==1) begin //master daughter board is a INPUT board
                temp_fifo[0]  = ~data[0] ;
                temp_fifo[1]  = ~data[1] ;
                temp_fifo[2]  = ~data[2] ;
                temp_fifo[3]  = ~data[3] ;
                temp_fifo[4]  = ~data[4] ;
                temp_fifo[5]  = ~data[5] ;
                temp_fifo[6]  = ~data[6] ;
                temp_fifo[7]  = ~data[7] ;
                temp_fifo[8]  = ~data[8] ;
                temp_fifo[9]  = ~data[9] ;
                temp_fifo[10] = ~data[10];
                temp_fifo[11] = ~data[11];
                temp_fifo[12] = ~data[12];
                temp_fifo[13] = ~data[13];
                temp_fifo[14] = ~data[14];
                temp_fifo[15] = ~data[15];
            end
            else begin //master daughter board is a OUTPUT board
                temp_fifo[15:0] = 16'h5555;
            end
                     
            if (sb==1) begin // The second daughter board is a INPUT board
                temp_fifo[16]  = ~data[16];
                temp_fifo[17]  = ~data[17];
                temp_fifo[18]  = ~data[18];
                temp_fifo[19]  = ~data[19];
                temp_fifo[20]  = ~data[20];
                temp_fifo[21]  = ~data[21];
                temp_fifo[22]  = ~data[22];
                temp_fifo[23]  = ~data[23];
                temp_fifo[24]  = ~data[24];
                temp_fifo[25]  = ~data[25];
                temp_fifo[26]  = ~data[26];
                temp_fifo[27]  = ~data[27];
                temp_fifo[28]  = ~data[28];
                temp_fifo[29]  = ~data[29];
                temp_fifo[30]  = ~data[30];
                temp_fifo[31]  = ~data[31];
            end
            else begin
                temp_fifo[31:16] = 16'h5555;
            end
            
            state <= SM_WRITE_REQ;
        end
        
        SM_WRITE_REQ: begin
            //if (!fifo_full && temp_fifo != prev_fifo) begin
                wreq      <= 1;         // request FIFO write
                //prev_fifo <= temp_fifo;  // store new data
                fifo_data <= {6'b0101, b, sb, temp_fifo[31:0]};
				//fifo_data <= {6'b000000, 1'b1, 1'b0, 32'h5555_5555};
            //end
            //else begin
            //    wreq  <= 0;
            //    fifo_data <= fifo_data;
            //end
				state <= SM_SCAN; 
        end
        
        SM_WRITE: begin
            wreq  <= 0;
            state <= SM_SCAN; 
        end
        
        default: begin
            wreq  <= 0;
            state <= SM_SCAN; 
        end
    endcase
    
end    

endmodule                     