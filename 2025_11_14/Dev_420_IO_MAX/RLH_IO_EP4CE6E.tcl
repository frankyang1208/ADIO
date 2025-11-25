#------------------GLOBAL--------------------#
set_global_assignment -name RESERVE_ALL_UNUSED_PINS "AS INPUT TRI-STATED"
set_global_assignment -name ENABLE_INIT_DONE_OUTPUT OFF

#时钟引脚
set_location_assignment	PIN_23	   -to CLOCK

                                   
#TX RX                             
set_location_assignment	PIN_28     -to TX_IO
set_location_assignment	PIN_3      -to TX_CLK

set_location_assignment	PIN_7      -to RX_IO
set_location_assignment	PIN_2	     -to RX_CLK


#LED对应的引脚
set_location_assignment	PIN_51	   -to LED[0]
set_location_assignment	PIN_52	   -to LED[1]
set_location_assignment	PIN_53	   -to LED[2]
set_location_assignment	PIN_54	   -to LED[3]
set_location_assignment	PIN_55	   -to LED[4]
set_location_assignment	PIN_58	   -to LED[5]
set_location_assignment	PIN_59	   -to LED[6]
set_location_assignment	PIN_60	   -to LED[7]
set_location_assignment	PIN_64	   -to LED[8]
set_location_assignment	PIN_65	   -to LED[9]
set_location_assignment	PIN_66	   -to LED[10]
set_location_assignment	PIN_67	   -to LED[11]
set_location_assignment	PIN_68	   -to LED[12]
set_location_assignment	PIN_69	   -to LED[13]
set_location_assignment	PIN_70	   -to LED[14]
set_location_assignment	PIN_71	   -to LED[15]
                                   
#BOARD TYPE SELECT                 
set_location_assignment	PIN_50	   -to IO_SEL
set_location_assignment	PIN_124	   -to SUB_BRD_TYPE
#set_location_assignment	PIN_128	 -to SIO[4]
set_location_assignment	PIN_11	   -to FIBER_STATUS


#TEST
set_location_assignment	PIN_110    -to TP1
set_location_assignment	PIN_111	   -to TP2
set_location_assignment	PIN_38	   -to TP3
set_location_assignment	PIN_39	   -to TP4



#MAIN_IO
set_location_assignment	PIN_72	  -to IO[0]
set_location_assignment	PIN_73	  -to IO[1]
set_location_assignment	PIN_74	  -to IO[2]
set_location_assignment	PIN_75	  -to IO[3]
set_location_assignment	PIN_76	  -to IO[4]
set_location_assignment	PIN_77	  -to IO[5]
set_location_assignment	PIN_80	  -to IO[6]
set_location_assignment	PIN_83	  -to IO[7]

set_location_assignment	PIN_84	  -to IO[8]
set_location_assignment	PIN_85	  -to IO[9]
set_location_assignment	PIN_86	  -to IO[10]
set_location_assignment	PIN_87	  -to IO[11]
set_location_assignment	PIN_100	  -to IO[12]
set_location_assignment	PIN_104	  -to IO[13]
set_location_assignment	PIN_105	  -to IO[14]
set_location_assignment	PIN_106	  -to IO[15]


#Second_IO
set_location_assignment	PIN_115	  -to SIO[15]
set_location_assignment	PIN_119	  -to SIO[14]
set_location_assignment	PIN_120	  -to SIO[13]
set_location_assignment	PIN_121	  -to SIO[12]
set_location_assignment	PIN_126	  -to SIO[11]
set_location_assignment	PIN_127	  -to SIO[10]

set_location_assignment	PIN_132	  -to SIO[9]
set_location_assignment	PIN_133	  -to SIO[8]
set_location_assignment	PIN_135	  -to SIO[7]
set_location_assignment	PIN_136	  -to SIO[6]
set_location_assignment	PIN_137   -to SIO[5]
set_location_assignment	PIN_138	  -to SIO[4]

set_location_assignment	PIN_141   -to SIO[3]
set_location_assignment	PIN_142	  -to SIO[2]

set_location_assignment	PIN_143	  -to SIO[1]
set_location_assignment	PIN_144	  -to SIO[0]


