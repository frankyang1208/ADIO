module muxbus(
     inout reg[15:0] data,
     
     output reg[15:0] adc,
     output reg[15:0] dac,
     
     input [2:0] a
);


always@(*)
begin
    case(a[2:0])
    	3'b001: adc = data;
    	3'b010: dac = data;
    	default:
    	   begin
    	      adc = 16'bz;
    	      dac = 16'b0;
    	   end
    endcase
end	

endmodule 