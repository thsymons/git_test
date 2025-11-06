###################################
# Enables assertions when chip_if.enable_assertions is set to 1
# This is needed because assertions are disabled by default with TCL command
# And seems to required TCL to re-enabled them - doesn't work with $asserton

set top_testbench tb_top.top_testbench
set chip_if ${top_testbench}.chip_if_inst

proc turn_on_assertions {} {
  assertion -on -all -strict on
  puts "*** Assertions enabled via assertions_setup.tcl file ***"
}

set enable_assertions ${chip_if}.enable_assertions
stop -create -object $enable_assertions -execute {turn_on_assertions} -continue
#stop -create -object $enable_assertions -execute {assertion -on -all -strict on} -continue
puts "*** Assertions will be enabled via TCL ***"

