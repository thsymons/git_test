###################################
# vcd database probing and dumping
###################################

proc run_cmd {cmd} {
  puts "vcd.tcl> cmd=$cmd"
  eval $cmd
}

set array_size 128000

# Use the jobman "--waves_depth N" option to set the capture depth
set depth "all"
if { [info exists ::env(WAVES_DEPTH)] } {
  set depth $env(WAVES_DEPTH)
  }
puts "vcd.tcl> depth: $depth"

# Use the jobman "--ports_only" option to change probe_opts from -all to -ports
set probe_opts "-all"
if { [info exists ::env(WAVES_PROBE_OPTS)] } {
  set probe_opts $env(WAVES_PROBE_OPTS)
  }
puts "vcd.tcl> probe_opts: $probe_opts"

  

run_cmd "database -open waves -vcd -into waves.vcd -default -timescale ns"

run_cmd "probe -create -database waves $probe_opts -depth $depth -packed $array_size -unpacked $array_size chip_tb_top.top_testbench.top_gasket.Idigtop"

# Use the jobman "--waves_start 1.23m" option to set the start time for waveform capture
# The default is to capture from the start of the simulation, onwards.
set start_time_defined 0
set start_time 0
if { [info exists ::env(waves_start_dump_time)] } {
  set start_time $::env(waves_start_dump_time)
  set start_time_defined 1
  }
if { [info exists ::env(WAVES_START_TIME)] } {
  set start_time $::env(WAVES_START_TIME)
  set start_time_defined 1
  }
if { $start_time_defined == 1} {
  puts "vcd.tcl> waves start: $start_time"
  database -disable waves
  run -absolute $start_time
  database -enable waves
  }

# Use the jobman "--waves_stop 4.56ms" option to set the stop time for waveform capture
# The default is to capture thru the end of the simulation.
set stop_time_defined 0
set stop_time 0
if { [info exists ::env(waves_stop_dump_time)] } {
  set stop_time $::env(waves_stop_dump_time)
  set stop_time_defined 1
  }
if { [info exists ::env(WAVES_STOP_TIME)] } {
  set stop_time $::env(WAVES_STOP_TIME)
  set stop_time_defined 1
  }
if { $stop_time_defined == 1} {
  puts "vcd.tcl> waves stop: $stop_time"
  run -absolute $stop_time
  database -disable waves
  }
