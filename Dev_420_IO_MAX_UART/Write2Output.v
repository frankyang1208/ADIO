module Write2Output(
                  output reg[15:0] io1, 
                  output reg[15:0] io2,     
                  output reg[15:0] led1,
                  output reg[15:0] led2,
                  output reg rxb,
                  output reg rxsb,
                  output reg rq,
                  
                  input valid,
                  input [35:0] idata,
                  input b,
                  input sb,
                  input clk
                  ); 
                  
reg[7:0] cnt;
reg[35:0] data;
reg[35:0] tdata;
//reg rxb;
//reg rxsb;


always @(posedge clk) 
begin
    cnt = cnt +  8'd1;
end              
           
initial
begin
    cnt = 0;
    led1 = 16'h0;
    led2 = 16'h0;
    io1 = 16'h0;
    io2 = 16'h0;
    rq  = 0;
    data = 36'h0;
    tdata = 36'h0;
    rxb = 1;
    rxsb = 1;
end
			  
always @(posedge clk) 
begin
         if (cnt == 0)   
            begin
               if (b == 0 || sb == 0)
                  rq <= 1;
               else 
                  rq <= 0;
            end
         else if (cnt == 1)
             begin
                 if (valid==1)
                   begin
                     data <= idata;
                     tdata <= data;
                   end
                 else 
                    data <= tdata;
                 
                 rq <= 0;
              end 
         else if (cnt == 2)
              begin
                 rxb <= data[33];
                 rxsb <= data[32]; 
              end
        else if (cnt==3)
              begin
                  if (b==0)  //The daughter main board is output.
                    begin
                        if (rxb==0)
                        begin
                             io1[15:0] <= 16'h0;
                             led1[15:0] <= 16'h0;
                        end
                        else 
                        begin
                             io1[15:0] <= data[15:0];
                             led1[15:0] <= data[15:0];
                        end
                    end
                  else if (b==1)
                    begin
                          io1[15:0] <= 16'h0;
                          led1[15:0] <= 16'h0; 
                    end
                    
                 if (sb==0)   
                   begin
                       if (rxsb==0)
                        begin
                             io2[15:0] <= 16'h0;
                             led2[15:0] <= 16'h0;
                        end
                        else 
                        begin
                             io2[15:0] <= data[31:16];
                             led2[15:0] <= data[31:16];
                        end
                   end
                 else if (sb==1) 
                   begin
                        io2[15:0] <= 16'h0;
                        led2[15:0] <= 16'h0;
                   end
              end
end
endmodule 