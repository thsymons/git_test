# Removing lsf calls and everything is done locally
#set_proofgrid_mode shell 

set_proofgrid_shell {/tools/platform2/lsf/10.1/linux2.6-glibc2.3-x86_64/bin/bsub -q low -R "rusage[mem=20000]" -K}

set_proofgrid_socket_communication on 
set_proofgrid_per_engine_max_jobs 5
# Dump database every 15 minutes just incase I kill run I have data.
database -init_unicov -app unr -interval 15m

include $env(XUNR_PROJECT)/jg_constraints.tcl
include $env(XUNR_PROJECT)/jg_manual_constraints.tcl
check_unr -setup -coverage {block fsm expr toggle}

clock -none
reset -none
# Told by jasper to set in tcl script
set_clock_auto_stabilize on
reset -shm $env(XUNR_PROJECT)/waves.shm -simulate_internal -time $env(XUNR_RESET_TIME) -time_scale ps -exact
exec date
get_design_info 
# check_unr -prove -handle_loops -shallow_analysis -prove_opts { -verbosity 4 }
check_unr -prove -shallow_analysis -prove_opts { -verbosity 5 }

# check_unr -list -type unreachable
check_unr -list -type unprocessed -file $env(XUNR_PROJECT)/unprocessed_results.txt
report -results -file $env(XUNR_PROJECT)/results_shallow.txt
database -export_unicov
report -summary -info -file $env(XUNR_PROJECT)/summary_shallow.txt
report -summary -info
