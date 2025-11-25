module TxIOData(output reg tx,
            output reg rq,
            
            input [35:0] data,
            input  valid,
            input clk//,
            //input status
            );  
           
reg[31:0] head = 32'h7cd215d8; 
reg[35:0] iodata = 32'h0;
reg[35:0] iotemp = 32'h0;
reg[15:0] crc;
reg[15:0] crc_tmp;
reg[7:0] data_in;
integer i,k;
reg feedback;

reg[7:0] cnt;
reg even_bit;


initial
begin
   cnt = 0;
   rq  = 0;
   even_bit = 1'b0; 
end

always @(posedge clk) 
begin
    cnt = cnt +  8'd1;
end

/////////////////////////////////////////////////////////////////////////////////////////////////////////
//
//  7C | D2 | 15 | D8 | X | X |  I/O | I/O | ---------32 bit IO ------------------| CRC high | CRC low |
//
/////////////////////////////////////////////////////////////////////////////////////////////////////////
always @(posedge clk)  
begin
         if (cnt < 32)   
            begin
                tx <=  head[31];
                head <= {head[30:0],head[31]};
                if (cnt==31) // && status)
                   rq  <= 1;  // read req signal to ADC FIFO
            end
         else if (cnt == 32)
             begin
                 tx <= 1;
                 if (valid)
                    begin 
                        iodata <= data[35:0];  
                        iotemp <= data[35:0];   
                    end
                 else
                    iodata <= iotemp;
                 
                 crc_tmp <= 16'b0;    //触发器中的初始值十分重要 
              end 
         else if (cnt == 33)
              begin
                  tx <= 0;
                  rq <= 0; 
                  for(k=0; k<5; k=k+1)
                  begin
                      if (k==0)
                              data_in = iodata[7:0];
                      else if (k==1)
                              data_in = iodata[15:8]; 
                      else if (k==2)
                              data_in = iodata[23:16];
		     			        else if (k==3)
                              data_in = iodata[31:24];
		     			        else if (k==4)
                              data_in = {6'b000000, iodata[33:32]};
                      for(i=7; i>=0; i=i-1)
                      begin
                          feedback     = crc_tmp[15] ^ data_in[i];
                          crc_tmp[15]  = crc_tmp[14];
                          crc_tmp[14]  = crc_tmp[13];
                          crc_tmp[13]  = crc_tmp[12];
                          crc_tmp[12]  = crc_tmp[11] ^ feedback;
                          crc_tmp[11]  = crc_tmp[10];
                          crc_tmp[10]  = crc_tmp[9];
                          crc_tmp[9]   = crc_tmp[8];
                          crc_tmp[8]   = crc_tmp[7];
                          crc_tmp[7]   = crc_tmp[6];
                          crc_tmp[6]   = crc_tmp[5];
                          crc_tmp[5]   = crc_tmp[4] ^ feedback;
                          crc_tmp[4]   = crc_tmp[3];
                          crc_tmp[3]   = crc_tmp[2];
                          crc_tmp[2]   = crc_tmp[1];
                          crc_tmp[1]   = crc_tmp[0];
                          crc_tmp[0]   = feedback;
                      end
                  end
              end
         else if (cnt >= 34 && cnt<70)
              begin
                tx <= iodata[35];
		     		    iodata[35:0] <= {iodata[34:0],iodata[35]};
		     		    if (cnt==69)
		     		         crc <= crc_tmp;  
              end
         else if (cnt >= 70 && cnt<86) 
              begin
                 tx <=  crc[15];
                 crc <= {crc[14:0],crc[15]};
              end
        else 
              begin
                 case (even_bit)
                 1'b1:
                    begin
                    tx <= 0;
                    even_bit <= 1'b0;
                    end
                 1'b0:
                    begin
                    tx <= 1;
                    even_bit <= 1'b1; 
                    end
                 endcase
              end
end

endmodule                     