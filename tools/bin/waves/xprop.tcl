#Executes when --xprop option given on jobman command line
# NOTE here the "run 1" is just an example, in reality we should enable xprop 
# after the initial reset release
xprop -off
run 1
stop -create -condition {[value %d tb_top.top_testbench.amp_inst[0].chip_top.amp_if_inst.rstb] == 1} -execute {xprop -on} -continue run
#xprop -on
