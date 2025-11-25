module RxIOData(
	    output reg[35:0] iodata,
	    output reg       rdy, 
      output reg       headdone,
      input            rx,
	    input            clk);
           
             
reg[7:0]  cnt;
reg[31:0] q;
reg[35:0] data;
reg[35:0] datatmp;

reg[15:0] crc;
reg[15:0] crc_tmp;

//reg firstIO;
//reg secondIO;



initial
begin
   cnt = 0;
   headdone = 0;
   rdy = 0;
   data = 36'h0;
   datatmp = 36'h0;
   //firstIO = 0;
   //secondIO = 0;
end

always @(posedge clk)  //recv 4 head byte
begin
      q[31:0] = {q[30:0],rx};
end

/////////////////////////////////////////////////////////////////////////////////////////////////////////
//
//  7C | D2 | 15 | D8 | 1 | 0 |  b | sb | ---------32 bit IO ------------------| CRC high | CRC low |
//
/////////////////////////////////////////////////////////////////////////////////////////////////////////

always @(posedge clk) 
begin
    if (!headdone)
    begin
       if (q == 32'h7cd215d8) 
	     begin   
	         cnt = 31;  
	         headdone = 1'b1; 
	         rdy = 0;
	         //rx;  The first 'X'
	     end
    end
    else 
    begin
         //if (cnt == 32)
             // rx; The second 'X'
         //else 
			   if (cnt >= 33 && cnt< 69)           //rx the 36 bits valid data 
             data[35:0] <= {data[34:0],rx};
         else if (cnt>=69 && cnt<85)
             crc[15:0] <= {crc[14:0], rx}; 
         else if (cnt==85)
             crc_io;
         else if (cnt==86)
            begin
                 if (crc == crc_tmp)
                   begin
                       rdy      <= 1'b1;
                       iodata   <= data;
                       datatmp  <= data;
                       //headdone <= 0;
                   end
                 else 
                   begin
                      iodata <= datatmp; 
                   end
            end
         else if (cnt==87)
            begin
                 rdy <= 1'b0;
                 headdone <= 0;
            end
    end
    cnt = cnt +  8'd1;
end  

task crc_io;
integer   i,k;
reg[7:0]  data_in;
reg       feedback;
begin
    crc_tmp = 16'b0;
    for(k=0; k<5; k=k+1)
      begin
         if (k==0)
                 data_in = data[7:0];
         else if (k==1)
                 data_in = data[15:8]; 
         else if (k==2)
                 data_in = data[23:16];
    	   else if (k==3)
                 data_in = data[31:24];
         else if (k==4)
                 data_in = {6'b000000, data[33:32]};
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
endtask

endmodule                     
