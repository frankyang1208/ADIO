// Copyright (C) 1991-2011 Altera Corporation
// Your use of Altera Corporation's design tools, logic functions 
// and other software and tools, and its AMPP partner logic 
// functions, and any output files from any of the foregoing 
// (including device programming or simulation files), and any 
// associated documentation or information are expressly subject 
// to the terms and conditions of the Altera Program License 
// Subscription Agreement, Altera MegaCore Function License 
// Agreement, or other applicable license agreement, including, 
// without limitation, that your use is for the sole purpose of 
// programming logic devices manufactured by Altera and sold by 
// Altera or its authorized distributors.  Please refer to the 
// applicable agreement for further details.

// PROGRAM		"Quartus II 64-Bit"
// VERSION		"Version 11.0 Build 208 07/03/2011 Service Pack 1 SJ Full Version"
// CREATED		"Wed Aug 15 08:40:46 2018"

module DIORX(
	rx,
	rq,
	rclk,
	clk10m,
	valid,
	tp,
	data
);


input wire	rx;
input wire	rq;
input wire	rclk;
input wire	clk10m;
output wire	valid;
output wire	tp;
output wire	[35:0] data;

wire	rxclk;
wire	SYNTHESIZED_WIRE_0;
wire	[35:0] SYNTHESIZED_WIRE_1;
wire	SYNTHESIZED_WIRE_2;





RxIOData	b2v_inst(
	.rx(rx),
	.clk(rxclk),
	.rdy(SYNTHESIZED_WIRE_0),
	.headdone(tp),
	.iodata(SYNTHESIZED_WIRE_1));


DIOBUFF	b2v_inst1(
	.wrreq(SYNTHESIZED_WIRE_0),
	.wrclk(rxclk),
	.rdreq(rq),
	.rdclk(rclk),
	.data(SYNTHESIZED_WIRE_1),
	.rdempty(SYNTHESIZED_WIRE_2),
	.q(data));

assign	valid =  ~SYNTHESIZED_WIRE_2;

assign	rxclk = clk10m;

endmodule
