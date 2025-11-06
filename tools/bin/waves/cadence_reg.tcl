###################################
# shm database probing and dumping
###################################

###############################################################
# Setup control variables below to set what gets saved to waves
###############################################################
#
# Set depth of modules saved
# Don't save verilog cells by default, but save full depth
# Set to "all" to include cells, or "n" to give depth in hierarchy (but use "all" instead of "0")
set depth "to_cells"

# Set start_dump and/or stop_dump to control time when dumping begins or ends
# If no start_dump is given, dumping begins at time zero
# If no stop_dump is given, dumping continues to end of sim
# set start_dump 80ms
# set stop_dump  120ms

# Options to waves file creation
# Combine all options to database command here
# Always use -incsize.  Significantly speeds up wave viewing for large files, viewer automatically manages multiple *.trn files
# Include -event to save all changes in a single delta cycle (instead of just last value).  Makes wavefile BIG.
set database_opts "-incsize 256M" 

# Options to probe command
# Combine all options to probe command here
# Use -ports here when possible, speeds up sim considerably and can dramatically speed up wave viewing
# Use -memories to save multi-dimensional arrays.  Use -packed N to limit it to N elements for packed arrays, -unpacked N for unpacked arrays.
set probe_opts "-all"

# Specify modules to save waves (comment out tb_top line and replace with specific modules to save)
set digtop tb_top.top_testbench.top_gasket
set probe_list {}
lappend probe_list tb_top
#lappend probe_list $digtop.ccm_wrapper.ccm_regs
#lappend probe_list $digtop.usb_audio_bridge

# Specify SV Packages or UVM components to dump to waves
# Package dumping is funky.  Your mileage may vary.
# Dumping full uvm_pkg::uvm_top makes wavefile HUGE
# Dump UVM component hierarchy with "$uvm:{uvm_test_top}".  This seems to work well.
set pkg_list {}
#lappend pkg_list "$uvm:{uvm_test_top}"
#lappend pkg_list uvm_pkg::uvm_top
#

# Specify modules to exclude from waves file - saves everything else you've specified, but also excludes modules listed here
# Set 'save_excluded_ports' to 0 if you don't want to even save just the ports for excluded modules
set save_excluded_ports 1
set excludes_list {}
# put each module to exclude here
#lappend excludes_list $digtop.ccm_wrapper
#lappend excludes_list $digtop.m0p_usb_ss
#lappend excludes_list $digtop.usb_audio_bridge


# Environment variables can override options
if { [info exists ::env(WAVES_DEPTH)] } {
  set depth $env(WAVES_DEPTH)
}

if { [info exists ::env(WAVES_DATABASE_OPTS)] } {
  set database_opts $env(WAVES_DATABASE_OPTS)
}

if { [info exists ::env(WAVES_PROBE_OPTS)] } {
  set probe_opts $env(WAVES_PROBE_OPTS)
}

if { [info exists ::env(WAVES_TOP)] } {
  set top $env(WAVES_TOP)
}

if { [info exists ::env(SIM_GUI)] } {
  lappend pkg_list "$uvm:{uvm_test_top}"
}

set probe_cmds {}
proc setup_probes {} {
  foreach $cmd probe_cmds {
    eval $cmd
  }
}

###########################################################################
# Process all options and issue commands
# 
# Note: Useful to first put commands in variables, to see expansion in log,
# as eval alone doesn't always display expansion.
# Also: commands don't echo when inside if, or loop.  Use variable and eval.
###########################################################################

# Setup excludes, if any
set excludes ""
foreach x $excludes_list {
  set excludes [concat $excludes "-exclude" $x]
}

set database_cmd "database waves $database_opts -default"
eval $database_cmd
lappend probe_cmds $database_cmd
set probes [join $probe_list " "]
set probe_cmd "probe $probes $probe_opts $excludes -depth $depth"
eval $probe_cmd
lappend probe_cmds $probe_cmd

if { [llength $pkg_list] > 0 } {
  set probes [join $pkg_list " "]
  set probe_cmd "probe $probes -all -dynamic -memories -depth all"
  puts $probe_cmd
  eval $probe_cmd
  lappend probe_cmds $probe_cmd
}

# Always save all interfaces since they have no ports
probe -all -dynamic -memories -depth all -packed 64000 -unpacked 64000 tb_top.top_instance.chip_if_inst

# Save just ports for excluded modules, if enabled
if { $save_excluded_ports == 1 && [llength $excludes_list] > 0 } {
  set probes [join $excludes_list " "]
  set probe_cmd "probe $probes -ports -depth to_cells"
  puts $probe_cmd
  eval $probe_cmd
  lappend probe_cmds $probe_cmd
}

# Delay start of dumping
if { [info exists start_dump] } {
  probe -disable *
  stop -create -name start_waves -time $start_dump -absolute -execute {probe -enable *} -continue
}

# Terminate dumping early
if { [info exists stop_dump] } {
  stop -create -name stop_waves -time $stop_dump -absolute -execute {probe -disable *} -continue
}

# Show all permanently disabled assertions
assertion -list -depth all -multiline -permoff tb_top
probe -create -assertions -assertdebug -depth all 

assertion -on -all -strict on

run

