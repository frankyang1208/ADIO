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
// CREATED		"Thu Apr 05 10:15:16 2018"

module DAC(
	wclk,
	wreq,
	rclk,
	status,
	rxdata,
	a0,
	a1,
	blink,
	data1,
	data2,
	ldac,
	ledd,
	rs,
	wr
);


input wire	wclk;
input wire	wreq;
input wire	rclk;
input wire	status;
input wire	[63:0] rxdata;
output wire	[1:0] a0;
output wire	[1:0] a1;
output wire	[3:0] blink;
output wire	[15:0] data1;
output wire	[15:0] data2;
output wire	[1:0] ldac;
output wire	[3:0] ledd;
output wire	[1:0] rs;
output wire	[1:0] wr;

wire	SYNTHESIZED_WIRE_0;
wire	[63:0] SYNTHESIZED_WIRE_1;
wire	SYNTHESIZED_WIRE_2;
wire	SYNTHESIZED_WIRE_3;





DACControl	b2v_inst(
	.valid(SYNTHESIZED_WIRE_0),
	.clk(rclk),
	.status(status),
	.idata(SYNTHESIZED_WIRE_1),
	.rq(SYNTHESIZED_WIRE_3),
	.A0(a0),
	.A1(a1),
	.blink(blink),
	.LDAC(ldac),
	.ledd(ledd),
	.odata1(data1),
	.odata2(data2),
	.RS(rs),
	.WR(wr));
	defparam	b2v_inst.FS_1ST_END = 4'b0110;
	defparam	b2v_inst.FS_2ST_END = 4'b1010;
	defparam	b2v_inst.FS_LDAC2A = 4'b0101;
	defparam	b2v_inst.FS_LDAC2B = 4'b1001;
	defparam	b2v_inst.FS_RD_FIFO = 4'b0010;
	defparam	b2v_inst.FS_RQ = 4'b0001;
	defparam	b2v_inst.FS_SEL_CHA = 4'b0011;
	defparam	b2v_inst.FS_SEL_CHB = 4'b0111;
	defparam	b2v_inst.FS_START = 4'b0000;
	defparam	b2v_inst.FS_WR_PUTDATA = 4'b0100;
	defparam	b2v_inst.FS_WR_PUTDATB = 4'b1000;

assign	SYNTHESIZED_WIRE_0 =  ~SYNTHESIZED_WIRE_2;


fifo2	b2v_inst4(
	.wrreq(wreq),
	.wrclk(wclk),
	.rdreq(SYNTHESIZED_WIRE_3),
	.rdclk(rclk),
	.data(rxdata),
	.rdempty(SYNTHESIZED_WIRE_2),
	.q(SYNTHESIZED_WIRE_1));


endmodule
