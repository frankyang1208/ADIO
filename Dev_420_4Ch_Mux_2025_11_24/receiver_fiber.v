module receiver_fiber(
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
reg[31:0] q;
reg[63:0] data;
reg[63:0] datatmp;

reg[39:0] DIOdata;   
reg[39:0] DIOdatatmp;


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
   cnt               = 0;
   headdone          = 0;
   rdyi              = 0;
   rdya              = 0;
   data              = 64'h0;
   datatmp           = 64'h0;
   io                = 0;
   lost_conn         = 0;    // <--- added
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
    if (!headdone && !lost_conn) begin
        if (q == 32'h7cd215d8) begin 
	        cnt      = 31;  
	        headdone <= 1'b1; 
	        rdyi     <= 0;
	        rdya     <= 0;
	        sender   <= rx; 
	    end
        else begin
            headdone <= 1'b0; 
	        rdyi     <= 0;
	        rdya     <= 0;
            cnt     = 0;
        end 
    end
    else if (headdone && !lost_conn) begin
        if (cnt == 32) begin
           io <= rx;
        end
        else if (cnt >= 33 && cnt< 65) begin         //rx the first 32 bits of ADC/DAC data
           data[63:0] <= {data[62:0],rx};
        end
        else if (cnt>=69 && cnt<101) begin            //cnt>=65 && cnt<69  this period is sync data, ignore it
           data[63:0] <= {data[62:0],rx};       //rx the second 32 bits of ADC/DAC data
        end
        else if (cnt>=101 && cnt<121) begin       //rx the first 20 bits of I/O data
            DIOdata[39:0] <= {DIOdata[38:0], rx};
        end
        else if (cnt>=125 && cnt<145) begin
            DIOdata[39:0] <= {DIOdata[38:0], rx}; //rx the second 18 bits of INPUT data
        end
        else if (cnt >= 145 && cnt <161) begin
            crc[15:0] <= {crc[14:0], rx};
            if (cnt == 160) begin
                crc_adc_io;
            end  
        end 
		  else if (cnt == 161) begin
            if (crc_tmp[15:0] == crc[15:0]) begin
                rdya             <= 1'b1;
                dataa[63:0]      <= data[63:0]; 
                datatmp[63:0]    <= data[63:0];
                           
                rdyi             <= 1'b1; 
                datai[39:0]      <= DIOdata[39:0]; 
                DIOdatatmp[39:0] <= DIOdata[39:0];
            end
            else  begin //if crc is wrong, don't save incoming data. 
                rdyi  <= 1'b0; 
                rdya  <= 1'b0; 
                dataa[63:0] <= datatmp[63:0]; 
                datai[39:0] <= DIOdatatmp[39:0]; 
            end
				headdone <= 1'b0;	
		  end 
		  else begin
		      rdya    <= 1'b0;
				rdyi    <= 1'b0;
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
                 data_in = DIOdata[39:32];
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
