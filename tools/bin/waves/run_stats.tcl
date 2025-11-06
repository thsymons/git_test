#date
if { [info exists ::env(ENABLE_XPROP)] } {
  if { [expr {$env(ENABLE_XPROP) eq "Y"}] } {
    # Disable xprop at time zero to eliminate zero-time warnings
    xprop -off
    run 1
    xprop -on
  }
}
#date
