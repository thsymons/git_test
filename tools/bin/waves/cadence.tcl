###################################
# Setup probes for saving waves
###################################

# Save waves in 256M pieces - dramatically improves wave viewing performance
set database_opts "-incsize 256M"

# '-all' saves everything.  Set to '-ports' to save just module ports (or use --ports_only option)
set probe_opts "-all"

# Set default option for memories
set memory_opts "-memories -packed 128000 -unpacked 128000"

source $env(DEMO)/tools/bin/waves/setup.tcl

run_cmd "database waves $database_opts $glitch_opts -default"

if { $save_full_waves == 1 } {
  probe -depth all -all $memory_opts tb_top
} else {
  ### add same probes for each chip instance
  for {set cn 0} {$cn < $chip_count} {incr cn} {
    set top_gasket [lindex ${top_gasket_list} $cn]
    set top_testbench [lindex ${top_testbench_list} $cn]
    set digtop [lindex ${digtop_list} $cn]
    run_cmd "probe -depth all -all $memory_opts ${top_testbench}.chip_if_inst"
    # Add any new probes here
    run_cmd "probe -depth all $probe_opts $memory_opts $excludes $digtop"
  }
  ### always show top few levels of everything
  run_cmd "probe -depth 7 $probe_opts tb_top"
}
puts "probe_opts=$probe_opts"
puts "memory_opts=$memory_opts"
puts "excludes=$excludes"

### call standard tasks after probes setup
post_probe_setup

# Show all permanently disabled assertions
#assertion -list -depth all -multiline -permoff tb_top

# assertion -on -all -strict on

#assertion -on -all -strict on
