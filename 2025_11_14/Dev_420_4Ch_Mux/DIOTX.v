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

// PROGRAM		"Quartus II"
// VERSION		"Version 11.0 Build 208 07/03/2011 Service Pack 1 SJ Full Version"
// CREATED		"Tue Nov 11 15:46:19 2025"

module DIOTX(
	wreq,
	wclk,
	rclk,
	rxio,
	full,
	TX_IO,
	TX_CLK
);


input wire	wreq;
input wire	wclk;
input wire	rclk;
input wire	[39:0] rxio;
output wire	full;
output wire	TX_IO;
output wire	TX_CLK;

wire	SYNTHESIZED_WIRE_0;
wire	SYNTHESIZED_WIRE_1;
wire	SYNTHESIZED_WIRE_2;
wire	[39:0] SYNTHESIZED_WIRE_3;





DIOFIFO	b2v_inst(
	.wrreq(wreq),
	.wrclk(wclk),
	.rdreq(SYNTHESIZED_WIRE_0),
	.rdclk(rclk),
	.data(rxio),
	.wrfull(full),
	.rdempty(SYNTHESIZED_WIRE_1),
	.q(SYNTHESIZED_WIRE_3));

assign	SYNTHESIZED_WIRE_2 =  ~SYNTHESIZED_WIRE_1;


transmitter_io	b2v_inst3(
	.clk(rclk),
	.valid(SYNTHESIZED_WIRE_2),
	.data(SYNTHESIZED_WIRE_3),
	.tx(TX_IO),
	.clk_tx(TX_CLK),
	.rq(SYNTHESIZED_WIRE_0));


endmodule
