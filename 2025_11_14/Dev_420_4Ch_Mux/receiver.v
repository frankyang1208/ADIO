module receiver(
      output reg       sender,
	  output reg[39:0] datai,
	  output reg       rdyi, 
	  output reg       rdya, 
      output reg[63:0] dataa,
      output reg       headdone,
      output reg       io,
      output reg       lost_conn,     // <--- added: lost connection signal
      input            rx,
	  input            clk);
           
             
reg[7:0]  cnt;
reg[23:0] cnttemp;
reg[31:0] q;
reg[63:0] data;
reg[63:0] datatmp;

reg[35:0] DIOdata;   
reg[35:0] DIOdatatmp;


reg[15:0] crc;
reg[15:0] crc_tmp;

//--------------------------------------------------------------------
// Lost connection detection with solid reconnect logic
//--------------------------------------------------------------------
reg [9:0]  head_wait_counter;   // wait 1000 cycles for header
reg [31:0] lost_timer;          // 2-second timer
localparam TWO_SECOND_CYCLES = 32'd20_000_000;  // adjust for clock

initial
begin
   cnt = 0;
   headdone = 0;
   rdyi = 0;
   rdya = 0;
   data = 64'h0;
   datatmp = 64'h0;
   io = 0;
   lost_conn = 0;          // <--- added
   head_wait_counter = 0;   // <--- added
end

always @(posedge clk)  //recv 4 head byte
begin
      q[31:0] = {q[30:0],rx};
end

//----------------------------------------------------------
// Lost connection detection logic
//----------------------------------------------------------
always @(posedge clk) begin
    if (lost_conn) begin
        // Lost connection already detected
        if (lost_timer > 0) begin
            lost_timer <= lost_timer - 1'b1;   // hold for 2 seconds
        end 
        else begin
            // After 2 seconds, resume header checking
            if (q == 32'h7cd215d8) begin
                // Header found again ? connection restored
                lost_conn <= 1'b0;
                head_wait_counter <= 0;
            end
            else begin
                // Still lost ? stay lost
                lost_conn <= 1'b1;
            end
        end
    end 
    else begin
        // Normal operation: check for missing header
        if (!headdone) begin
            if (q == 32'h7cd215d8) begin
                head_wait_counter <= 0; // reset if header found
            end
            else if (head_wait_counter < 10'd1000) begin
                head_wait_counter <= head_wait_counter + 1'b1;
            end
            else begin
                // header missing too long ? lost connection
                lost_conn <= 1'b1;
                lost_timer <= TWO_SECOND_CYCLES;
                head_wait_counter <= 0;
            end
        end
        else begin
            // reset wait counter once header is being processed
            head_wait_counter <= 0;
        end
    end
end


always @(posedge clk) 
begin
    if (!headdone && !lost_conn) 
    begin
       if (q == 32'h7cd215d8) 
	    begin   
	        cnt = 31;  
	        headdone = 1'b1; 
	        rdyi = 0;
	        rdya = 0;
	        cnttemp[7:0] = 147;    //any data which is greater than 145
	        sender = rx; 
	    end
    end
    else if (headdone && !lost_conn) 
    begin
             if (cnt == 32)
                io <= rx;
             else if (cnt >= 33 && cnt< 65)          //rx the first 32 bits of ADC/DAC data
                data[63:0] <= {data[62:0],rx};
             else if (cnt>=69 && cnt<101)            //cnt>=65 && cnt<69  this period is sync data, ignore it
                data[63:0] <= {data[62:0],rx};       //rx the second 32 bits of ADC/DAC data
             else 
                begin
                     if (io==1)
                     begin
                         if (cnt>=101 && cnt<119)       //rx the first 18 bits of I/O data
                               DIOdata[35:0] <= {DIOdata[34:0], rx};
                         else if (cnt>=123 && cnt<141)
                               DIOdata[35:0] <= {DIOdata[34:0], rx}; //rx the second 18 bits of INPUT data
                         else if (cnt >= 141 && cnt <149)
                               crc[15:0] <= {crc[14:0], rx};  
                         cnttemp <= {8'd152, 8'd151, 8'd150};
                     end
                     else if (io==0)
                     begin
                         if (cnt>=101 && cnt<109)
                         begin
                           crc[15:0] <= {crc[14:0], rx};
                           cnttemp <= {8'd112, 8'd111, 8'd110}; // This is OK. 
                         end
                     end
                     
                     if (cnt == cnttemp[7:0])
                     begin
                           if (io==1)
                              crc_adc_io;
                           else if (io==0)
                              crc_adc;
                     end
                     else if (cnt == cnttemp[15:8])
                     begin
                          if (sender==1)  //if sender is ADC and this board is DAC, then get the data
                          begin
                              if (crc_tmp[7:0] == crc[7:0])
                              begin
                                    if (io==1)
                                    begin
                                         rdya <= 1'b1;
                                         dataa <= data; 
                                         datatmp <= data;
                                         
                                         rdyi <= 1'b1; 
                                         datai <= {4'b0000,DIOdata}; 
                                         DIOdatatmp <= DIOdata;
                                         
                                    end
                                    else if (io==0)
                                    begin
                                         rdya <= 1'b1;
                                         dataa <= data; 
                                         datatmp <= data;
                                    end
                                    headdone <= 0;
                              end
                              else  //if crc is wrong, don't save incoming data. 
                              begin
                                    rdyi <= 1'b0; 
                                    rdya <= 1'b0; 
                                    dataa <= datatmp; 
                                    datai <= {4'b0000,DIOdatatmp}; 
                              end
                         end
                         else // if sender is DAC, ADC field data is a invalid data, only save the IO data.
                         begin
                              if (io==1)
                              begin
                                  rdyi <= 1'b1; 
                                  datai <= {4'b0000,DIOdata};
                              end
                         end
                     end
                     else if (cnt == cnttemp[23:16])
                     begin
                          rdyi <= 1'b0;
                          rdya <= 1'b0;
                          headdone <= 0;
                     end
                end    
    end
    cnt = cnt +  8'd1;
end  

task crc_adc_io;
integer   i,k;
reg[7:0]  data_in;
reg       feedback;
begin
    crc_tmp = 16'b0;
    for(k=0; k<13; k=k+1)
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
                 data_in = data[39:32];
    	   else if (k==5)
                 data_in = data[47:40];
    	   else if (k==6)
                 data_in = data[55:48];
    	   else if (k==7)
                 data_in = data[63:56];
         else if (k==8)
                 data_in = DIOdata[7:0];
         else if (k==9)
                 data_in = DIOdata[15:8];
         else if (k==10)
                 data_in = DIOdata[23:16];
         else if (k==11)
                 data_in = DIOdata[31:24];
         else if (k==12)
                 data_in = {4'b0000, DIOdata[35:32]};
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
    crc_tmp = 16'b0;
    for(k=0; k<8; k=k+1)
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
                 data_in = data[39:32];
    	   else if (k==5)
                 data_in = data[47:40];
    	   else if (k==6)
                 data_in = data[55:48];
    	   else if (k==7)
                 data_in = data[63:56];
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
