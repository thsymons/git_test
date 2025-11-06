########################################################################################
# Custom jobman options
#
# Example without arguments:
# self.createCustomOption(
#   name="q",
#   help="compile somewhat quietly",
#   expand='-comp-opts=-q',
# )
#
# Example with argument:
# self.createCustomOption(
#   name="timeout",
#   help="Sim timeout in microseconds",
#   expand='-sim-opts="+TIMEOUT={0}"',
#   nargs=1
# )
#
# Example output of jobman -ch custom_options
# jobman -ch custom_options
# Custom Option   Resolved To             Description
# ----------      ----------------------  -----------------------------------------------
# --bar           -source all -w cadence  Enables Cadence waveform dumping
# --foo arg1      -source all -w arg1     Enables waveform dumping and sets waveform type
########################################################################################

################# Import external options #######################
import os
if 'HWSW' in os.environ:
  hwsw_custom_options=f"{os.environ['HWSW']}/tools/hwsw_custom_options.py"
  if os.path.exists(hwsw_custom_options):
    exec(open(hwsw_custom_options, 'rb').read())

##################  Sim control options #######################
self.createCustomOption(
  name="uvm_test",
  help="UVM testname to use",
  expand='-sim-opts="+UVM_TESTNAME={0}"',
  nargs=1
)

self.createCustomOption(
  name="q",
  help="compile somewhat quietly",
  expand='-comp-opts=-q',
)

self.createCustomOption(
  name="Q",
  help="compile very quietly",
  expand='-comp-opts=-Q',
)

self.createCustomOption(
  name="timeout",
  help="Sim timeout in microseconds",
  expand='-sim-opts="+TIMEOUT={0}"',
  nargs=1
)

self.createCustomOption(
  name="rand",
  help="Use random seed",
  expand='-make-opts-sim="RAND_OPTION=Y"',
)

self.createCustomOption(
  name="xprof",
  help="Enable advanced performance profiler (use -T xprof to view)",
  expand='-make-opts-build="ENABLE_XPROF=Y"',
)

self.createCustomOption(
  name="profile",
  help="Enable basic performance profiler (see xmprof.out for results)",
  expand='-sim-opts="-profile"',
)

self.createCustomOption(
  name="profile_signals",
  help="Enable performace profiler, with report of high-frequency signals (results in xmprof.out, slows sim down by >3X)",
  expand='-comp-opts="-enable_prof_info" -sim-opts="-profile -rdprofile"',
)

self.createCustomOption(
  name="xprop",
  help="Enable X-Prop (Enables enhanced propagation of X-values, similar to gatesims)",
  expand='-make-opts-build="ENABLE_XPROP=Y" -make-opts-sim="ENABLE_XPROP=Y" -sim-opts="-input $(DEMO)/tools/bin/waves/xprop.tcl"',
)

self.createCustomOption(
  name="rand_init_roms",
  help="Enable random initialization of ROMS, arg=0,1,R,seed",
  expand='-make-opts="RAND_INIT_ROMS={0}"',
  nargs=1
)

self.createCustomOption(
  name="rand_init_rams",
  help="Enable random initialization of RAMS, arg=0,1,R,seed",
  expand='-make-opts="RAND_INIT_ROMS={0}"',
  nargs=1
)

self.createCustomOption(
  name="rand_init",
  help="Enable random initialization of hierarchy defined in ProjMakefile.header, arg=0,1,R,seed",
  expand='-make-opts="RAND_INIT_ALL={0}"',
  nargs=1
)

self.createCustomOption(
  name="pwr_aware",
  help="Enable power-aware gatesims",
  expand='-make-opts-build="GATESIM_PWR_AWARE=Y"',
)

self.createCustomOption(
  name="run",
  help="When running with --indago, have simulation start running immediately",
  expand='-sim-opts=-run',
)

self.createCustomOption(
  name="fpga",
  help="Enable FPGA DUT compile",
  expand='-make-opts-build="USE_FPGA=Y"',
)

self.createCustomOption(
  name="nobom",
  help="Skip bom generation step and use existing file lists",
  expand='-make-opts-build="SKIP_BOM=Y"',
)

self.createCustomOption(
  name="en_mc_compile",
  help="Enable multicore compile/elab....uses two CPUs rather than just one.",
  expand='-make-opts-build="XRUN_MULTICORE_COMPILE=Y"',
)

self.createCustomOption(
  name="mc_max_cores",
  help="Enable multicore compile, and set Max number of CPUs to use for compile/elab",
  expand='-make-opts-build="MC_MAX_CORES={0} XRUN_MULTICORE_COMPLIE=Y"',
  nargs=1
)

self.createCustomOption(
  name="noclassdep",
  help="Reduce class dependencies and speedup compile/reduce memory footprint",
  expand='-comp-opts="-reduce_classdep"',
)

self.createCustomOption(
  name="save_checkpoints",
  help="Enable save/restore for Indago",
  expand='-comp-opts="-process_save +define+ENABLE_SAVE_AND_RESTORE" -sim-opts="-process_save" -make-opts-sim="USE_MCDUMP=N"',
)

self.createCustomOption(
  name="from_checkpoint",
  help="Start execution from startup checkpoint",
  expand='-sim-opts="-process_save -r {0}" -make-opts-sim="SNAPSHOT_OPTS= USE_MCDUMP=N PROMOTE_WARNINGS=N" -T sim_only',
  nargs=1
)

self.createCustomOption(
  name="map",
  help="Select port for default register traffic",
  expand='-sim-opts="+MAP={0}"',
  nargs=1
)

self.createCustomOption(
  name="rtl_test",
  help="Enable Directed RTL TESTS in chip_top",
  expand='-comp-opts "+define+RTL_TEST"',
)

self.createCustomOption(
  name="uvm_run_phase",
  help="Use UVM startup instead of DTB startup tasks",
  expand='-sim-opts "+UVM_RUN_PHASE=1"',
)

self.createCustomOption(
  name="l",
  help="Run given regression.  Looks for testlist in $DEMO/tests/lists",
  expand='-l "$DEMO/tests/lists/{0}"',
  nargs=1
)

self.createCustomOption(
  name="disable_watchdog_timer",
  help="disables watchdog timer from issuing timeout errors when no activity is detected",
  expand='-sim-opts="+ENABLE_WATCHDOG_TIMER=0"',
)

self.createCustomOption(
  name="set_max_runtime_after_error",
  help="Sets max time, in ms, that sim continues running after first error. Set negative to disable",
  expand='-sim-opts="+MAX_RUNTIME_AFTER_ERROR={0}"',
  nargs=1
)

self.createCustomOption(
	name="no_uvm_local",
	help="Do not use local copy of UVM",
  expand="-make-opts=UVM_LOCAL=N"
)

self.createCustomOption(
  name="dut_only",
  help="Compile only DUT, skip all testbench files",
  expand='-make-opts-build="DUT_ONLY=Y"',
)

self.createCustomOption(
  name="use_vtimescale",
  help="Use -vtimescale option instead of override_timescale.  Defines timescale for modules with no explicit timescale given.",
  expand='-make-opts="USE_VTIMESCALE=Y"',
)

self.createCustomOption(
  name="rm_cov",
  help="Delete coverage directory (cov_work) to enable new collection",
  expand='-make-opts-sim "RM_COV_DIR=Y"',
)

self.createCustomOption(
  name="uvm_trackers",
  help="Enable built-in UVM tracker files from txn recording",
  expand='-comp-opts="+define+CDNS_TEXT_RECORD"',
)

self.createCustomOption(
  name="tb_lint",
  help="enable Verissimo TB-lint",
  expand='-make-opts-build "TB_LINT=Y"',
)

self.createCustomOption(
  name="mcl",
  help="Multicore simulation option (how many cores to use for xmsim)",
  expand='-sim-opts=" -mcl {0}"',
  nargs=1
)

####################### Debug options ############################

self.createCustomOption(
  name="constraint_debug",
  help="Displays useful debug messages for randomization constraints",
  expand='-sim-opts "-xceligen utrace"',
)

self.createCustomOption(
  name="rand_id",
  help="generate testcase for given randomization ID",
  expand='-sim-opts="-xceligen tc_call_id={0}"',
  nargs=1
)

self.createCustomOption(
  name="heartbeat",
  help="Enable xceligen heartbeat option",
  expand='-sim-opts="-xceligen show_options -xceligen heartbeat_plus"',
)

self.createCustomOption(
  name="seed_debug",
  help="Show seeds used for each randomization call",
  expand='-sim-opts="-svrnc heartbeat -setenv XM_SVRNC_DBG_SEED=1"',
)

self.createCustomOption(
  name="enable_default_vseq_timeouts",
  help="Enable default timeout in base vseq",
  expand='-sim-opts="+ENABLE_DEFAULT_VSEQ_TIMEOUTS=1"',
)

self.createCustomOption(
  name="disable_default_vseq_timeouts",
  help="Disable default timeout in base vseq",
  expand='-sim-opts="+ENABLE_DEFAULT_VSEQ_TIMEOUTS=0"',
)

self.createCustomOption(
  name="no_max_delta_kill",
  help="Disable automatic termination when MAX_DELTA_CYCLES reached",
  expand='-make-opts-sim="MAX_DELTA_CYCLES=0"',
)

self.createCustomOption(
	name="no_exit_on_max_delta_cycles",
	help="Do not exit simulator after MAX_DELTA_CYCLES reached",
	expand='-make-opts-sim="DELTA_DO_NOT_QUIT=Y"',
)

self.createCustomOption(
  name="assert_debug",
  help="Enable assertion debug options in wave viewer",
  expand='-make-opts-sim="assert_debug=1"',
)

self.createCustomOption(
  name="vdebug",
  help="Enable sim to run in Verisium Debugger GUI",
  expand="-gui -sim-opts='+INDAGO +UVM_MAX_QUIT_COUNT=999 -indago -enable_tpe -input @\"ida_probe -log\" -input @\"set assert_stop_level never\"' -make-opts-sim=\"SIM_RUN=\"",
)

self.createCustomOption(
  name="linedebug",
  help="Include -linedebug when using debugger or interactive cmdline.  Sim runs slower, but more RTL debug capability.  Should always use this if you are debugging a zero-time hang",
  expand='-make-opts-sim="ENABLE_LINEDEBUG=Y"',
)

self.createCustomOption(
  name="combined_run",
  help="Run compile/sim as a single xrun step",
  expand='-T combined_run',
)

self.createCustomOption(
  name="xargs",
  help="Add any xrun args to sim, launch with -T combined_run",
  expand="-make-opts=COMBINED_RUN_OPTS='\"{0}\"' -T combined_run",
  nargs=1
)

self.createCustomOption(
  name="debug_dump",
  help="Dump UVM Topology, Factory and Config DB at end of elaboration phase",
  expand='-sim-opts="+DEBUG_DUMP=1"',
)

self.createCustomOption(
  name="signals",
  help="Specify signals file to be used with -T option when opening waves file",
  expand='-make-opts-sim="SIGNALS_FILE={0}"',
  nargs=1
)

####################### Dynamic test loading options ############################

def valid_checkpoints(values):
  # define valid checkpoints here
  ckpts = [ 'startup_complete', 'debug' ]
  if values[0] not in ckpts:
    sys.exit("Invalid checkpoint: %s, valid checkpoints=%s" % (values[0], ','.join(ckpts)))

self.createCustomOption (
  name="create_dbs",
  help="create a dynamic base snapshot from given checkpoint",
  expand='-noassert -comp-opts "-mkdbssnap -name initdbs -process_save +define+ENABLE_SAVE_AND_RESTORE" -make-opts-build="DBS_NAME={0}" -sim-opts="-name initdbs -cds_implicit_tmpdir libdir -process_save +UVM_MAX_QUIT_COUNT=99" -make-opts-sim="ENABLE_LIB_VPI=N PROMOTE_WARNINGS=N"',
  # FIXME: -noassert required for now, else get bogus assertion errors
  # Note: UVM_MAX_QUIT_COUNT set to ensure sim gets to checkpoint.  Can be overridden on cmdline.
  action=valid_checkpoints,
  nargs=1
)

self.createCustomOption (
  name='load_dbs',
  help="load from a previously created dynamic base snapshot, using given checkpoint",
  expand='-T combined_run -noassert -make-opts="LOAD_DBS=Y DBS_NAME={0}" -make-opts-sim="ENABLE_LIB_VPI=N PROMOTE_WARNINGS=N" -sim-opts="+ENABLE_DYNAMIC_LOADING=Y"',
  action=valid_checkpoints,
  nargs=1
)

self.createCustomOption (
  name='set_dbs_path',
  help="optionally set path to the previously created dynamic base snapshot",
  expand='-make-opts="DBS_PATH={0}"',
  nargs=1
)

####################### Logfile options ############################
self.createCustomOption(
  name="verbo",
  help="Select fine-grain verbosity filtering",
  expand='-sim-opts="+verbo={0}"',
  nargs=1
)

self.createCustomOption(
  name="uvm_log",
  help="Set format options for UVM log messages.  std, wide, FW,CF,HW,CH,ID,AC",
  expand='-make-opts-sim="UVM_LOG_FORMAT={0}"',
  nargs=1
)

####################### Errors, warnings options ########################
self.createCustomOption(
  name="promote_warnings",
  help="Enable promotion of compile/sim warnings to errors",
  expand='-make-opts-build="PROMOTE_WARNINGS=Y" -make-opts-sim="PROMOTE_WARNINGS=Y"',
)

self.createCustomOption(
  name="no_warning_promotions",
  help="Disable promotion of sim warnings",
  expand='-make-opts-build="PROMOTE_WARNINGS=N" -make-opts-sim="PROMOTE_WARNINGS=N"',
)

self.createCustomOption(
  name="max_quit",
  help="Set max error limit before sim terminates",
  expand='-make-opts-sim="UVM_MAX_QUIT_COUNT={0} SIM_ERROR_MAX={0}"',
  nargs=1
)

self.createCustomOption(
  name="build_errors",
  help="Set max compile errors before build terminates",
  expand='-make-opts-build="BUILD_ERROR_MAX={0}"',
  nargs=1
)

self.createCustomOption(
  name="sim_errors",
  help="Set max runtime errors before sim terminates",
  expand='-make-opts-sim="SIM_ERROR_MAX={0}"',
  nargs=1
)

self.createCustomOption(
  name="suppress_real_warnings",
  help="Suppresses all real warnings, and disables promotion of warnings.  Displays all warnings-to-be-promoted, to make it quicker to find them.",
  expand='-make-opts-build="SUPPRESS_REAL_WARNINGS=Y" -make-opts-sim="SUPPRESS_REAL_WARNINGS=Y"',
)

self.createCustomOption(
  name="enable_index_warnings",
  help="Enable static array index warnings (from -ii_warn)",
  expand='-make-opts-build="ENABLE_INDEX_WARNINGS=Y"'
)

self.createCustomOption(
  name="enable_all_index_warnings",
  help="Enable all array index warnings (from -ii_warn, cmdline use only)",
  expand='-make-opts-build="ENABLE_INDEX_WARNINGS=Y" -make-opts-sim="ENABLE_ALL_INDEX_WARNINGS=Y"'
)

self.createCustomOption(
  name="enable_all_index_warnings_sim",
  help="Run time option to enable all array index warnings.  Requires --enable_index_warnings for compile",
  expand='-make-opts-sim="ENABLE_ALL_INDEX_WARNINGS=Y"'
)

#################  Wavefile Options ##############################
self.createCustomOption(
  name="full_waves",
  help="Enable full hierarchy to be saved to waves (defaults to only digtop) with memories at inreased size limits",
  expand='-make-opts-sim="SAVE_FULL_WAVES=Y"',
)

self.createCustomOption(
  name="waves_memories",
  help="Specify dump preferences for memories (defaults -memories -packed 128000 -unpacked 128000)",
  expand='-make-opts-sim="WAVES_MEMORIES={0}"',
  nargs=1
)

self.createCustomOption(
  name="waves_start",
  help="Set time when wavefile starts saving waves.  Include time units - e.g. 100us",
  expand='-waves-start-dump-time={0}',
  nargs=1
)

self.createCustomOption(
  name="waves_stop",
  help="Set time when wavefile stops saving waves.  Include time units - e.g. 5ms",
  expand='-waves-stop-dump-time={0}',
  nargs=1
)

self.createCustomOption(
  name="ports_only",
  help="Set time when wavefile stops saving waves",
  expand='-make-opts-sim="WAVES_PROBE_OPTS=-ports"',
)

self.createCustomOption(
  name="waves_glitches",
  help="Enable glitch recording in waves",
  expand='-make-opts="WAVES_ENABLE_GLITCHES=Y"',
)

self.createCustomOption(
  name="waves_depth",
  help="Set depth for tb_top probe",
  expand='-make-opts-sim="WAVES_DEPTH={0}"',
  nargs=1
)

self.createCustomOption(
  name="dump_hierarchy",
  help="Dump module hierarchy to log and exit",
  expand='-make-opts="DUMP_HIERARCHY=Y="',
)

self.createCustomOption(
  name="iwaves",
  help="Run with Indago wave format",
  expand="-w indago -sim-opts='+INDAGO -input @\"ida_probe -log\"'",
)

self.createCustomOption(
  name="-unl",
  help="Use UNL netlist",
  expand='-make-opts-build="ms=1"',
)

self.createCustomOption(
  name="ams_test",
  help="Enable designer AMS TESTS in chip_top",
  expand='-comp-opts="+define+AMS_TEST"',
)

################ AMS Options ####################
self.createCustomOption(
  name="-ams",
  help="for ams sim",
  expand='-make-opts="ms=1 no_dres=1 runAms=1 cr=cr_saradc UVM_MAX_QUIT_COUNT=1000 SIM_ERROR_MAX=1000"   ',
)

self.createCustomOption(
  name="-config",
  help="for ams sim",
  expand='-make-opts="config={0}"',
  nargs=1
)

def parse_simlogsize(values):
  """ Converts to MB if units given """
  str_size = values[0]
  m = re.match(r'(\d+)(\D+)', values[0])
  if m:
    size = int(m.group(1))
    units = m.group(2)
    if units.upper() in ['GB', 'G']:
      size *= 1000
    size = str(size)
  values[0] = size

self.createCustomOption(
  name="max_simlog_size",
  help="Terminates sim if sim.log file exceeds given size. Use integer value and units: E.g. 10G or 500M",
  expand='-make-opts-sim="SIMLOGSIZE={0}"',
  action=parse_simlogsize,
  nargs=1
)

################ SVA_CONTROL Options ####################
self.createCustomOption(
	name="sva_log",
	help="Enable user-level logging from the SVA-control utility (outputs to sva_control.log)",
	expand='-sim-opts "+sva_control_list_file=sva_list.txt +sva_control_verbosity=debug"',
)

self.createCustomOption(
	name="sva_debug",
	help="Enable debug-level SVA-control utility messages for SV and VPI (normally needed only for util debug)",
	expand='-make-opts "vpi_debug=dpi,sva" -sim-opts "+sva_control_list_file=sva_list.txt +sva_control_verbosity=debug +sva_ctrl_debug_verbosity=debug"',
)

################ Misc Options ####################
self.createCustomOption(
  name="full_clean",
  help="Execute the clean_all makefile target",
  expand='-make-opts "USE_FULL_CLEAN=Y"',
)
self.createCustomOption(
  name="clean_all",
  help="Execute the clean_all makefile target",
  expand='-make-opts "USE_FULL_CLEAN=Y"',
)
