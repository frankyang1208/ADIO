#------------------GLOBAL--------------------#
set_global_assignment -name RESERVE_ALL_UNUSED_PINS "AS INPUT TRI-STATED"
set_global_assignment -name ENABLE_INIT_DONE_OUTPUT OFF

#时钟引脚
set_location_assignment	PIN_23	   -to CLOCK
                                   
#TX RX                             
set_location_assignment	PIN_66	   -to TX
set_location_assignment	PIN_68     -to RX

                                   
set_location_assignment	PIN_83	   -to FIBERLED
set_location_assignment	PIN_80	   -to FIBER_STATUS

#LED对应的引脚
set_location_assignment	PIN_73	   -to LED[0]
set_location_assignment	PIN_74	   -to LED[1]
set_location_assignment	PIN_75	   -to LED[2]
set_location_assignment	PIN_76	   -to LED[3]
                                   
#BOARD TYPE SELECT                 
set_location_assignment	PIN_84	   -to BRD[0]
set_location_assignment	PIN_85	   -to BRD[1]
set_location_assignment	PIN_86	   -to BRD[2]

#TEST
set_location_assignment	PIN_70	   -to TP1
set_location_assignment	PIN_77	   -to TP2
set_location_assignment	PIN_113	   -to TP3
set_location_assignment	PIN_64	   -to TP4
set_location_assignment	PIN_72	   -to TP5
set_location_assignment	PIN_112	   -to TP10
set_location_assignment	PIN_71	   -to TP11


#First ADC
set_location_assignment	PIN_34	  -to BYTESWAP[0]
set_location_assignment	PIN_33	  -to IMPULSE[0]
set_location_assignment	PIN_32	  -to SER_PAR[0]
set_location_assignment	PIN_31	  -to PD[0]
set_location_assignment	PIN_30	  -to BUSY[0]
set_location_assignment	PIN_28	  -to CS[0]
set_location_assignment	PIN_10	  -to READ[0]
set_location_assignment	PIN_11	  -to CNVST[0]
set_location_assignment	PIN_7	    -to RESET[0]
set_location_assignment	PIN_3	    -to EOC[0]
set_location_assignment	PIN_2	    -to AB[0]
set_location_assignment	PIN_1	    -to A0[0]

set_location_assignment	PIN_60	  -to D1[0]
set_location_assignment	PIN_59	  -to D1[1]
set_location_assignment	PIN_58    -to D1[2]
set_location_assignment	PIN_55	  -to D1[3]
set_location_assignment	PIN_54	  -to D1[4]
set_location_assignment	PIN_53	  -to D1[5]
set_location_assignment	PIN_52	  -to D1[6]
set_location_assignment	PIN_51	  -to D1[7]
set_location_assignment	PIN_50	  -to D1[8]
set_location_assignment	PIN_49 	  -to D1[9]
set_location_assignment	PIN_46	  -to D1[10]
set_location_assignment	PIN_42	  -to D1[11]
set_location_assignment	PIN_39	  -to D1[12]
set_location_assignment	PIN_38	  -to D1[13]
set_location_assignment	PIN_44	  -to D1[14]
set_location_assignment	PIN_43	  -to D1[15]


#Second ADC
set_location_assignment	PIN_87	  -to BYTESWAP[1]
set_location_assignment	PIN_100	  -to IMPULSE[1]
set_location_assignment	PIN_104	  -to SER_PAR[1]
set_location_assignment	PIN_105	  -to PD[1]
set_location_assignment	PIN_111	  -to BUSY[1]
set_location_assignment	PIN_114	  -to CS[1]
set_location_assignment	PIN_115	  -to READ[1]
set_location_assignment	PIN_119	  -to CNVST[1]
set_location_assignment	PIN_120   -to RESET[1]
set_location_assignment	PIN_121   -to EOC[1]
set_location_assignment	PIN_110   -to AB[1]
set_location_assignment	PIN_106   -to A0[1]

set_location_assignment	PIN_144	  -to D2[0]
set_location_assignment	PIN_143	  -to D2[1]
set_location_assignment	PIN_142   -to D2[2]
set_location_assignment	PIN_141	  -to D2[3]
set_location_assignment	PIN_138	  -to D2[4]
set_location_assignment	PIN_137	  -to D2[5]
set_location_assignment	PIN_136	  -to D2[6]
set_location_assignment	PIN_135	  -to D2[7]
set_location_assignment	PIN_133	  -to D2[8]
set_location_assignment	PIN_132   -to D2[9]
set_location_assignment	PIN_129	  -to D2[10]
set_location_assignment	PIN_128	  -to D2[11]
set_location_assignment	PIN_127	  -to D2[12]
set_location_assignment	PIN_126	  -to D2[13]
set_location_assignment	PIN_125	  -to D2[14]
set_location_assignment	PIN_124	  -to D2[15]


