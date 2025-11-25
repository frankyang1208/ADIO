module demuxpin(
     output reg[1:0] eoc,
     output reg[1:0] msb,
     
     input[1:0] ieoc,
     input[2:0] a
     );

always@(*)
begin
    eoc[1:0] = 2'b11; //active low
    msb[1:0] = 2'b00;
    case(a[2:0])
    	3'b001: eoc = ieoc;
    	3'b010: msb = ieoc;
    	default:;
    endcase
end	

endmodule 