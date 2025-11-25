//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    15:05:15 05/21/2018 
// Design Name: 
// Module Name:    debounce 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module debounce(
    input sig_in,
    input clk,
    output sig_out
    );

   reg [2:0] q;

   always @ (posedge clk)
         q <= {q[1:0], sig_in};

   assign sig_out = q[0] & q[1] & !q[2];
				
endmodule