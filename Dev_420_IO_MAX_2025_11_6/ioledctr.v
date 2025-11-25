module ioledctr(
output reg[15:0] led,

input b,
input [15:0] ledo,
input [15:0] idata,
input status
);		

always @(*)
begin
		    if (b)
          begin
            led[0]  = ~idata[0] ;
            led[1]  = ~idata[1] ;
            led[2]  = ~idata[2] ;
            led[3]  = ~idata[3] ;
            led[4]  = ~idata[4] ;
            led[5]  = ~idata[5] ;
            led[6]  = ~idata[6] ;
            led[7]  = ~idata[7] ;
            led[8]  = ~idata[8] ;
            led[9]  = ~idata[9] ;
            led[10] = ~idata[10];
            led[11] = ~idata[11];
            led[12] = ~idata[12];
            led[13] = ~idata[13];
            led[14] = ~idata[14];
            led[15] = ~idata[15];
          end
        else 
          begin
             if (status)
                led[15:0] = ledo[15:0];
             else 
                led[15:0] = 16'h0;
          end 
           
end 

endmodule