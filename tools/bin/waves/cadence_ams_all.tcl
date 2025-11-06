
###################################
## shm database probing and dumping
###################################
database -open -shm -into waves.shm waves -default
## Voltage probes
probe -create -database waves -all tb_top.top_testbench -depth all


####### Current probes #########
#save all I/O pin currents
probe -create tb_top.top_testbench.top_gasket -flow -ports -depth 1

