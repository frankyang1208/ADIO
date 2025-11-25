module div100( output reg div100,
             input clk50m
             ); 
           

reg [6:0] cnt;
			  
always @(posedge clk) 
begin
     if (cnt==7'h63)
     begin
        div10 <= 0;
        cnt<=0;
     end
     else
     begin 
         cnt   <= cnt+1;
         div10 <= 1;
     end
end


endmodule                     

