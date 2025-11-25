module transmitter(output reg tx,
                   output reg rq,
                   output reg rqi,
                   output reg h,
                   
                   
                   input  valida,
                   
                   input [63:0] data,
                   input clk,
                   input validi,
                   input [35:0] datai,
                   //input brd,
                   input io,  //connected to a IO INPUT Board, active high
						       input b
                   );  
           
reg[31:0] head = 32'h7cd215d8; 
reg[63:0] fifodata = 64'h0;
//reg[63:0] fifotemp = 64'h0;
reg[35:0] DIOdata = 36'h0;
reg[35:0] DIOtemp = 36'h0;
reg[15:0] crc, crc_tmp;


reg[7:0] cnt;
reg[3:0] sync = 4'b1010;
reg even_bit;
integer len;
reg[3:0] temp;

initial
begin
   cnt = 0;
   rq  = 0;
   rqi = 0; 
   even_bit = 1'b0; 
   h = 0;
end

always @(posedge clk) 
begin
    cnt = cnt +  8'd1;
    if (cnt == 169 && io)
           cnt = 0;
    if (cnt == 127 && !io) 
           cnt = 0;
end


always @(posedge clk)  
begin
         if (cnt < 32)   
                begin
                tx <=  head[31];
                head <= {head[30:0],head[31]};
                if (cnt==31)
                   begin
                      rq  <= 1;       //read req signal to ADC FIFO
                      if (io==1)  rqi <= 1;  // if connected to INPUT board then send a req signal to DIO FIFO
                      else if (io==0) rqi <= 0; 
                   end
                end
         else if (cnt == 32)      
              begin            
                 if (b==0) //ADC board
                   begin
                      if (valida)
                           fifodata <= data[63:0];
                      else  
                           fifodata <= 64'h0; //fifotemp;
                      if (io==1) //conntected to a IO board, read the input data, may not have 32 bits data.
                         begin
                           if (validi)
                             begin
                               DIOdata <= datai[35:0];  
                               DIOtemp <= datai[35:0];
                             end
                           else  //if can not get the data, then use the last time data to tx.
                             begin 
                               DIOdata <= DIOtemp;
                             end 
                         end 
                   end
                 else if (b==1)
                   begin
                       fifodata <= 64'h5555_5555_5555_5555; //fifotemp;
                       if (io==1) //conntected to a IO board, read the input data, may not have 32 bits data.
                         begin
                           if (validi)
                             begin
                               DIOdata <= datai[35:0];  
                               DIOtemp <= datai[35:0];
                             end
                           else  //if can not get the data, then use the last time data to tx.
                             begin 
                               DIOdata <= DIOtemp;
                             end 
                         end 
                   end
                tx <= b;  //b is the sender  ADC - tx= 0; DAC - tx=1
                crc_tmp = 16'b0;    //触发器中的初始值十分重要 
              end 
         else if (cnt == 33)   //IO- TX=1; NO_IO - TX=0
              begin          
                  if (io==1)  tx <=1; 
                  else if (io==0) tx <= 0;
                  rq <= 0; rqi <=0;
                  if (io)
                     crc_adc_io;
                  else 
                     crc_adc;
              end
         else if (cnt >= 34 && cnt<66) //tx out first 4 bytes ADC or DAC data (4 bytes)
              begin
                h <=1;
                tx <= fifodata[63];
		     		    fifodata[63:0] <= {fifodata[62:0],fifodata[63]};
              end
         else if (cnt>=66 && cnt<70)  //for better sync, insert some data into the frame
              begin
                h <=0;
                tx <= sync[3];
                sync[3:0] <= {sync[2:0], sync[3]};
              end
        else if (cnt>=70 && cnt<102)
              begin
                tx <= fifodata[63];
		     		    fifodata[63:0] <= {fifodata[62:0],fifodata[63]};
		     		    if (cnt==101)
		     		         crc <= crc_tmp;  
              end
        else  begin
                  if (io==1) //IO board connected
                  begin
                      
                       if (cnt>=102 && cnt<120) //the first 18 bits of IO data.
                       begin
                            tx <= DIOdata[35];
		     		                DIOdata[35:0] <= {DIOdata[34:0],DIOdata[35]};
                       end
                       else if (cnt>=120 && cnt<124)  //for better sync, insert some data into the frame
                       begin
                            tx <= sync[3];
                            sync[3:0] <= {sync[2:0], sync[3]};
                       end
                       else if (cnt>=124 && cnt<140) //the second 16 bits of IO data.
                       begin
                            tx <= DIOdata[35];
		     		                DIOdata[35:0] <= {DIOdata[34:0],DIOdata[35]};
                       end
                       else if (cnt>=140 && cnt<148) //Tx CRC low 8 bits
                       begin
                             tx <=  crc[7];
                             crc <= {crc[14:0],crc[15]};
                       end
                       else 
                          send_sync;
                  end
                  else if (io==0) //no IO board connected 
                  begin
                       if (cnt>=102 && cnt <110)
                       begin
                         tx <=  crc[7];
                         crc <= {crc[14:0],crc[15]};
                       end
                       else
                          send_sync; 
                  end
              end
end


task send_sync;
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
endtask

task crc_adc_io;
integer   i,k;
reg[7:0]  data_in;
reg       feedback;
begin
    for(k=0; k<12; k=k+1)
    begin
         if (k==0)
                 data_in = fifodata[7:0];
         else if (k==1)
                 data_in = fifodata[15:8]; 
         else if (k==2)
                 data_in = fifodata[23:16];
    	   else if (k==3)
                 data_in = fifodata[31:24];
    	   else if (k==4)
                 data_in = fifodata[39:32];
    	   else if (k==5)
                 data_in = fifodata[47:40];
    	   else if (k==6)
                 data_in = fifodata[55:48];
    	   else if (k==7)
                 data_in = fifodata[63:56];
         else if (k==8)
                 data_in = DIOdata[7:0];
         else if (k==9)
                 data_in = DIOdata[15:8];
         else if (k==10)
                 data_in = DIOdata[23:16];
         else if (k==11)
                 data_in = DIOdata[31:24];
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

task crc_adc;
integer   i,k;
reg[7:0]  data_in;
reg       feedback;
begin
    for(k=0; k<8; k=k+1)
    begin
         if (k==0)
                 data_in = fifodata[7:0];
         else if (k==1)
                 data_in = fifodata[15:8]; 
         else if (k==2)
                 data_in = fifodata[23:16];
    	   else if (k==3)
                 data_in = fifodata[31:24];
    	   else if (k==4)
                 data_in = fifodata[39:32];
    	   else if (k==5)
                 data_in = fifodata[47:40];
    	   else if (k==6)
                 data_in = fifodata[55:48];
    	   else if (k==7)
                 data_in = fifodata[63:56];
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