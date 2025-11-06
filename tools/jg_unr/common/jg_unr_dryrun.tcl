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
