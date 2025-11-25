module div40( output reg div40,
             input clk20m
             ); 
           

reg [5:0] cnt;
			  
always @(posedge clk20m) 
begin
     if (cnt==6'b100111)
     begin
        div40 <= 0;
        cnt<=0;
     end
     else
     begin 
         cnt   <= cnt+1;
         div40 <= 1;
     end
end


endmodule                     

