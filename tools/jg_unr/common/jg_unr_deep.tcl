set_log_timestamp_mode on
set_proofgrid_mode shell 
set_proofgrid_shell {/tools/platform2/lsf/10.1/linux2.6-glibc2.3-x86_64/bin/bsub -q bigmem -R "span[hosts=1] rusage[mem=40000]" -K -n %jg_engine_job_threads }

# set_proofgrid_shell {/grid/sfi/farm/bin/bsub -R "span[hosts=1] select[(OSREL==EE50||OSREL==EE60||OSREL==SLES11) && OSBIT==64 ] rusage[mem=20000]" -q lnx64 -P JASPER:2016.06:RD:TEST -W 6:00 -K -n %jg_engine_job_threads  }
set_proofgrid_socket_communication on 
set_proofgrid_per_engine_max_jobs 5


# Dump database every 15 minutes just incase I kill run I have data.
# database -init_unicov -app unr -interval 15m
database -init_unicov -app unr 

include $env(XUNR_PROJECT)/jg_constraints.tcl
include $env(XUNR_PROJECT)/jg_manual_constraints.tcl
check_unr -setup -coverage {block fsm expr toggle}

clock -none
reset -none
# Told by jasper to set in tcl script
set_clock_auto_stabilize on
global env
reset -shm $env(XUNR_PROJECT)/waves.shm -simulate_internal -time $env(XUNR_RESET_TIME) -time_scale ps -exact
exec date
get_design_info 
#check_unr -prove -handle_loops -prove_opts {-time_limit 1h -verbosity 5 }
check_unr -prove -handle_loops -prove_opts {-time_limit 9h -verbosity 5 }
#set_prove_per_property_time_limit 10m
set_prove_per_property_time_limit 30m
set_prove_per_property_time_limit_factor 0
set_prove_verbosity 4
# Unlimited total time to make sure each targets touched
set_prove_time_limit 0s
set_prove_time_limit 47h
prove -task {unr} -engine_mode {Tri B Am N}

# check_unr -list -type unreachable
check_unr -list -type unprocessed -file unprocessed_results.txt
report -results -file results_deep.txt
database -export_unicov
report -summary -info -file summary_deep.txt
report -summary -info


