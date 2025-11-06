
if {![info exists sys]} {
  set sys 0 
  }
puts "run_stats_abv.tcl: sys=$sys"

set tb_top tb_top
if {$sys==1} {
  set tb_top sys_tb_top
  }
puts "run_stats_abv.tcl: tb_top=$tb_top"

#set assert_report_incompletes 1
#date
assertion -on -all -strict on
#assertion -off -onfailure 2 -all
assertion -list -depth all -multiline -permoff ${tb_top}
#run
#date
status
assertion -summary -final
