# Executed when sim terminated after zero-delay infinite loop detected
# Functions runstep(N) and runext(N) are available to step through multiple
# lines of code
# Run one behavioral statement, stepping into subprogram calls
# Example:  runstep 10
proc runstep {cyc} {
  for { set x 0 } { $x <= [expr $cyc] } { incr x } {
    run -step;
    puts [where];
  }
}

# Run one behavioral statement, stepping over any subprogram calls
# Example:  runnext 10
proc runnext {cyc} {
  for { set x 0 } { $x <= [expr $cyc] } { incr x } {
    run -next;
    puts [where];
  }
}

# Same as runnext, but writes output to given file
# Example:  runnextf code_dump.txt 10
proc runnextf {filename cyc} {
  set fp [open $filename w]
  for { set x 0 } { $x <= [expr $cyc] } { incr x } {
    run -next;
    puts $fp [where];
  }
  close $fp
}

# Same as runstep, but writes output to given file
# Example:  runstepf code_dump.txt 10
proc runstepf {filename cyc} {
  set fp [open $filename w]
  for { set x 0 } { $x <= [expr $cyc] } { incr x } {
    run -step;
    puts $fp [where];
  }
  close $fp
}



puts "ERROR: INFINITE_LOOP_DETECTED"
where
drivers -active
runnext 10
where
puts "Use runstep N or runnext N to step through or over N lines"
puts "Or runstepf filename N or runnextf filename N to write output to filename"
if { [info exists ::env(DELTA_DO_NOT_QUIT)] } {
} else {
  quit
}

