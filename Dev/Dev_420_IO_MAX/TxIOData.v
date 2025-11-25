module TxIOData(output reg tx,
                output reg valid,
            input [31:0] data,
            input b,
            input sb,
            input clk
            );  
           
reg[31:0] head = 32'h7cd215d8; 
reg[31:0] iodata = 32'h0;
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
   even_bit = 1'b0; 
   valid = 0;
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
            end
         else if (cnt == 32)
             begin
                 tx <= 1; //random data
                 crc_tmp <= 16'b0;    //触发器中的初始值十分重要 
                 if (b==1) //master daughter board is a INPUT board
                 begin
                     iodata[0]  = ~data[0] ;
                     iodata[1]  = ~data[1] ;
                     iodata[2]  = ~data[2] ;
                     iodata[3]  = ~data[3] ;
                     iodata[4]  = ~data[4] ;
                     iodata[5]  = ~data[5] ;
                     iodata[6]  = ~data[6] ;
                     iodata[7]  = ~data[7] ;
                     iodata[8]  = ~data[8] ;
                     iodata[9]  = ~data[9] ;
                     iodata[10] = ~data[10];
                     iodata[11] = ~data[11];
                     iodata[12] = ~data[12];
                     iodata[13] = ~data[13];
                     iodata[14] = ~data[14];
                     iodata[15] = ~data[15];
                 end
                 else  //master daughter board is a OUTPUT board
                     iodata[15:0] = 16'h5555;
                     
                 if (sb==1) // The second daughter board is a INPUT board
                 begin
                     iodata[16]  = ~data[16];
                     iodata[17]  = ~data[17];
                     iodata[18]  = ~data[18];
                     iodata[19]  = ~data[19];
                     iodata[20]  = ~data[20];
                     iodata[21]  = ~data[21];
                     iodata[22]  = ~data[22];
                     iodata[23]  = ~data[23];
                     iodata[24]  = ~data[24];
                     iodata[25]  = ~data[25];
                     iodata[26]  = ~data[26];
                     iodata[27]  = ~data[27];
                     iodata[28]  = ~data[28];
                     iodata[29]  = ~data[29];
                     iodata[30]  = ~data[30];
                     iodata[31]  = ~data[31];
                 end
                 else 
                     iodata[31:16] = 16'h5555;
                 
              end 
         else if (cnt == 33)
              begin
                  tx <= 0;  //random data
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
                              data_in = {6'b000000, b, sb};
		     			        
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
         else if (cnt==34)
              begin
                 tx <= b;
					       valid <= 1;
              end
         else if (cnt==35)
              begin
                 tx <= sb;
              end
         else if (cnt >= 36 && cnt<68)
              begin
                //valid = 1;
                tx <= iodata[31];
		     		    iodata[31:0] <= {iodata[30:0],iodata[31]};
		     		    if (cnt==67)
		     		         crc <= crc_tmp;  
              end
         else if (cnt >= 68 && cnt<84) 
              begin
                 valid <= 0;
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