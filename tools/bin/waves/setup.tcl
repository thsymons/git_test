###################################
# shm database probing and dumping
###################################

###############################################################
# Setup control variables below to set what gets saved to waves
###############################################################

set max_chips 1

# Set to -event to enable glitches
set glitch_opts ""

# Checks to see if given path exists, returns 1 if it does, else 0
# Path can start from current scope

proc find_path {path} {
  set result 0
  if {[catch {scope $path}] == 0} {
    set result 1
  }
  puts "Searching for $path, result=$result"
  return $result
}

if { [info exists ::env(WAVES_MAX_CHIPS)] } {
  set max_chips $env(WAVES_MAX_CHIPS)
}

# Specify modules to save waves (comment out tb_top line and replace with specific modules to save)
set top_gasket_list {}
set top_testbench_list {}
set digtop_list {}
set mcu_top_list {}
set cpu_top_list {}
set ccm_top_list {}
set chip_count 0
for {set cn 0} {$cn < $max_chips} {incr cn} {
  set top_testbench tb_top.top_testbench
  set top_gasket ${top_testbench}.top_gasket
  if {[find_path $top_gasket] == 1} {
    if {[find_path $top_gasket] != 1} {
      set top_testbench ${top_testbench}.chip${cn}
    }
    set digtop ${top_gasket}.Idigtop
    if {[find_path $digtop] != 1} {
      set digtop $top_gasket
    }
    lappend top_gasket_list ${top_gasket}
    lappend top_testbench_list $top_testbench
    lappend digtop_list ${digtop}
    incr chip_count
  }
}

# Specify modules to exclude from waves file - saves everything else you've specified, but also excludes modules listed here
# Set 'save_excluded_ports' to 0 if you don't want to even save just the ports for excluded modules
set save_excluded_ports 0
set excludes_list {}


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

if { [info exists ::env(WAVES_ENABLE_GLITCHES)] } {
  set glitch_opts "-event"
}

if { [info exists ::env(WAVES_TOP)] } {
  set top $env(WAVES_TOP)
}

if { [info exists ::env(WAVES_MEMORIES)] } {
  set memory_opts $env(WAVES_MEMORIES)
}

# Dump module hierarchy to log and exit
if { [info exists ::env(DUMP_HIERARCHY)] } {
  describe [find -instances -recursive -scope [scope -tops] * -absolute]
  quit
}

set save_full_waves 0
if { [info exists ::env(SAVE_FULL_WAVES)] } {
  set save_full_waves 1
}

if { [info exists ::env(SIM_GUI)] } {
  lappend pkg_list "$uvm:{uvm_test_top}"
}

if { [info exists ::env(WAVES_EXCLUDE_CPU)] } {
  set excludes_list [concat $excludes_list $cpu_top_list]
}

if { [info exists ::env(WAVES_EXCLUDE_CCM)] } {
  set excludes_list [concat $excludes_list $ccm_top_list]
}

## Indago only setup
if { [info exists ::env(WAVES_SMARTLOG)] } {
  ida_probe -log -wave -wave_probe_args="test -depth all"
}

# -memories option requires -all
if {[string first "-all" $probe_opts] == -1} {
  puts "No '-all' in probe_opts - Disabling memory dump"
  set memory_opts ""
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

# Save just ports for excluded modules, if enabled
if { $save_excluded_ports == 1 && [llength $excludes_list] > 0 } {
  set probes [join $excludes_list " "]
  set probe_cmd "probe $probes -ports -depth to_cells"
  puts $probe_cmd
  eval $probe_cmd
}

proc run_cmd {cmd} {
  puts $cmd
  eval $cmd
}

proc post_probe_setup {} {
  global digtop_list
  # Delay start of dumping
  if { [info exists ::env(waves_start_dump_time)] } {
    puts "Waves will be saved starting: $::env(waves_start_dump_time)"
    probe -disable *
    stop -create -name start_waves -time $::env(waves_start_dump_time) -absolute -execute {probe -enable *} -continue
  }

  if { [info exists ::env(WAVES_AFTER_STARTUP)] } {
    probe -disable *
    set digtop [lindex ${digtop_list} 0]
    set startup_complete ${digtop}.chip_if_inst.m_startup_complete
    puts "digtop=$digtop startup_complete=$startup_complete"
    stop -create -object $startup_complete -execute {probe -enable *} -continue
    puts "Waves will be saved after startup completes"
  }

  # Terminate dumping early
  if { [info exists ::env(waves_stop_dump_time)] } {
    stop -create -name stop_waves -time $::env(waves_stop_dump_time) -absolute -execute {probe -disable *} -continue
  }
}
