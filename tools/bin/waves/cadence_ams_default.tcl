
###################################
## shm database probing and dumping
###################################
database -open -shm -into waves.shm waves -default
probe -create -database waves -all tb_top.top_testbench -depth 1

probe -create -database waves -all tb_top.top_testbench.I* -depth all
probe -create -database waves -all tb_top.top_testbench.top_gasket -depth 1 
probe -create -database waves -all tb_top.top_testbench.chip_if_inst -depth all
probe -create -database waves -all tb_top.top_testbench.top_gasket.Ianatop -depth 3 
probe -create -database waves -all tb_top.top_testbench.top_gasket.Idigtop -depth all 

####### Current probes #########
#save all I/O pin currents
probe -create tb_top.top_testbench.top_gasket -flow -ports -depth 1

