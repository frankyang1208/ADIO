module mux4(y,d0,d1,d2,d3,a);
output[1:0] y;
input[1:0] d0,d1,d2,d3;      
input[2:0] a; //3 bit board of type;
reg[1:0] y;

always@(d0 or d1 or d2 or d3 or a)
begin
    case(a[2:0])
    	3'b001: y = d0;
    	3'b010: y = d1;
    	3'b100: y = d2;
    	3'b111: y = d3;
    	default:y = 0;
    endcase
end	

endmodule 