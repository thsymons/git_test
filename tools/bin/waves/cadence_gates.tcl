###################################
# shm database probing and dumping
###################################

database -open -shm -into waves.shm waves -default
probe -create -database waves -all -depth 6 tb_top
## probe -create -database waves -all -depth 5 tb_top.top_testbench.top_gasket.top.Idigtop.Idigtop_no_swrap
#probe -create -assertions -assertdebug -depth all

#
assertion -on -all -strict on

