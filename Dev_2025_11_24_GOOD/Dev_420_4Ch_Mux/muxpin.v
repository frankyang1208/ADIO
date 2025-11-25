module muxpin(
    output reg[1:0] rw,
    output reg[1:0] cnld,
    output reg[1:0] rstp,
    output reg[1:0] abp,
    output reg[1:0] a0p,
    output reg[3:0] led,
	 output reg[3:0] blink,
    
    input[1:0] rd,
    input[1:0] wr,
     
    input[1:0] cn,
    input[1:0] ld,
    
    input[1:0] rst,
    input[1:0] rs,
    
    input[1:0] ab,
    input[1:0] a0d,
    input[1:0] a1d,
    
    input[3:0] leda,
    input[3:0] ledd,
	 input[3:0] blinka,
    input[3:0] blinkd,
    input      a //1 bit board of type; 
    //input clk   
);


always@(*)
//always @(posedge clk) 
begin
    case(a)
    	1'b1:
    	   begin
    	        rw = rd;
    	        cnld = cn;
    	        rstp  = rst;
    	        abp   = ab;
    	        a0p   = 2'b00;
    	        led   = leda;
				  blink = blinka;
    	   end 
    	1'b0: 
    	   begin
    	        rw = wr;
    	        cnld = ld;
    	        rstp  = rs;
    	        abp   = a1d;
    	        a0p   = a0d;
    	        led   = ledd;
				  blink = blinkd;
    	   end
    endcase
end	

endmodule 