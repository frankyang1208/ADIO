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
// CREATED		"Fri Sep 15 08:45:08 2017"

module muxbus(
	wr_en,
	Dataout,
	Datain,
	DIO
);


input wire	wr_en;
input wire	[15:0] Dataout;
output wire	[15:0] Datain;
inout wire	[15:0] DIO;

wire	[15:0] DW;

assign	Datain = DIO;



assign	DIO[0] = wr_en ? DW[0] : 1'bz;

assign	DIO[1] = wr_en ? DW[1] : 1'bz;

assign	DIO[10] = wr_en ? DW[10] : 1'bz;

assign	DIO[11] = wr_en ? DW[11] : 1'bz;

assign	DIO[12] = wr_en ? DW[12] : 1'bz;

assign	DIO[13] = wr_en ? DW[13] : 1'bz;

assign	DIO[14] = wr_en ? DW[14] : 1'bz;

assign	DIO[15] = wr_en ? DW[15] : 1'bz;

assign	DIO[2] = wr_en ? DW[2] : 1'bz;

assign	DIO[3] = wr_en ? DW[3] : 1'bz;

assign	DIO[4] = wr_en ? DW[4] : 1'bz;

assign	DIO[5] = wr_en ? DW[5] : 1'bz;

assign	DIO[6] = wr_en ? DW[6] : 1'bz;

assign	DIO[7] = wr_en ? DW[7] : 1'bz;

assign	DIO[8] = wr_en ? DW[8] : 1'bz;

assign	DIO[9] = wr_en ? DW[9] : 1'bz;

assign	DW = Dataout;

endmodule
