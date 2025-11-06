###################################
# verdi fsdb dump
###################################

set save_full_waves 0
if { [info exists ::env(SAVE_FULL_WAVES)] } {
  set save_full_waves 1
  set probe_list {}
}

set use_emu_paths 0
if { [info exists ::env(USE_FPGA)] } {
  set use_emu_paths 1
}

set chip_top tb_top.top_testbench.top_gasket
set chip_if_inst tb_top.top_testbench.chip_if_inst

call {$fsdbDumpfile} {"waves.fsdb"}

if { [info exists ::env(waves_start_dump_time)] } {
  set delay $::env(waves_start_dump_time)
  puts "Wave dumping will begin in $delay"
  time us
  run $::env(waves_start_dump_time)
}

# Break waves into multiple files, 250MB each
#call fsdbAutoSwitchDumpfile 25 "waves.fsdb" 20
if { $save_full_waves == 1 } {
  puts "*** Saving full waves ***"
call fsdbDumpvars 0 tb_top +all
} else {
  if { $use_emu_paths == 1 } {
    call {$fsdbDumpvars} 5 tb_top
    call {$fsdbDumpvars} 0 ${chip_top}
  } else {
  # Only save digtop to full hierarchy, save everything else only to depth of 5 (removes most of anatop, padtop, etc)
    call {$fsdbDumpvars} 5 tb_top
    #call {$fsdbDumpvars} 0 ${chip_top}.Idigtop
  }
}

if { [info exists ::env(waves_start_dump_time)] } {
  time us
  puts "Wave dumping begins now"
  run
}

# uncomment this line to save EVERYTHING, including memories and EENets, etc (and comment above dumpvar lines - I think)
#call fsdbDumpvars 0 tb_top +all
#
# Suppress saving specific instance
# fsdbDumpvars -suppress_instance path-to-instance

#call {$fsdbDumpSVA}
#
# Uncomment to enable saving multi-dimensional arrays:
#call {$fsdbDumpMDA}

#call {$fsdbDumpon}
#call {$fsdbDumpoff}
#
# To start saving waves after the sim begins, organize TCL file something like this:
# run 1500us
# call {$fsdbDumpvars} 0 tb_top.top_testbench.top_gasket.Idigtop
# run
#
# And if you want waves to stop after some time, use this instead of just 'run'
# run 1ms
# call {$fsdbDumpoff}
# run


