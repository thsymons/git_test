# /proj/dv_dev_tb/workareas/jhowell/trunk/digital/digtop/constraint/digtop_unr_constraint.csv
if { [catch {stopat {demo_instance.top_gasket.Idigtop.ready_1_ready} } msg] } {
  puts "WARNING (/proj/dv_dev_tb/workareas/jhowell/trunk/digital/digtop/constraint/digtop_unr_constraint.csv) $msg"
}
if { [catch { assume -name {demo_instance.top_gasket.Idigtop.ready_1_ready} {demo_instance.top_gasket.Idigtop.ready_1_ready == 1'h0} } msg] } {
  puts "WARNING (/proj/dv_dev_tb/workareas/jhowell/trunk/digital/digtop/constraint/digtop_unr_constraint.csv) $msg"
}


