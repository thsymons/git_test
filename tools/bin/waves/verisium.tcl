###################################
# Setup probes for saving waves
###################################

# Save waves to 256M pieces - improves wave viewing performance
set database_opts "-incsize 256M"

# '-all' saves everything.  Set to '-ports' to save just module ports (or use --ports_only option)
set probe_opts "-all"

# Set default option for saving memories
set memory_opts "-memories -packed 128000 -unpacked 128000"

source $env(DEMO)/tools/bin/waves/setup.tcl

if { $glitch_opts == "-event" } {
  set glitch_opts "-wave_glitch_recording"
}

eval "ida_database -open -wave_db_args \"$database_opts\""

# Always save all interfaces since they have no ports sys_tb_top.top_testbench.ICHIP_TOP.chip_if_inst

if { $save_full_waves == 1 } {
  ida_probe -wave -wave_probe_args=" -all -memories -depth all -packed 128000 -unpacked 128000 sys_tb_top"
} else {
  ### add same probes for each chip instance
  for {set cn 0} {$cn < $chip_count} {incr cn} {
    set top_gasket [lindex ${top_gasket_list} $cn]
    set digtop [lindex ${digtop_list} $cn]
    ida_probe  -wave -wave_probe_args=" -depth all $probe_opts $memory_opts $excludes $top_gasket.chip_if_inst"
    # Add any new probes here
    eval "ida_probe -wave -wave_probe_args=\" -depth all $probe_opts $memory_opts ${digtop}\" $glitch_opts"
  }
  ### always show top few levels of everything
  ida_probe -wave -wave_probe_args=" -depth 7 $probe_opts sys_tb_top"
  eval "ida_probe -wave -wave_probe_args=\" -depth all -all $memory_opts sys_tb_top.top_testbench.sys_if_inst\""
}
puts "probe_opts=$probe_opts"
puts "memory_opts=$memory_opts"
puts "excludes=$excludes"

### call standard tasks after probes setup
post_probe_setup

# Do not stop on assertion errors in GUI
set assert_stop_level never

# Show all permanently disabled assertions
#assertion -list -depth all -multiline -permoff sys_tb_top

# assertion -on -all -strict on

#assertion -on -all -strict on
