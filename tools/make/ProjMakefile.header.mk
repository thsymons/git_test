##############################
## Project Make header begin
##############################

#Disable sim.history generation ???
export MSXRUN_HISTORY_OFF

tb_name        = $(PROJ)
unit_tb_name   = "UNDEF"
unit_tb_dir    = "UNDEF"

# Variables modified and passed in from jobman
gui                  = 0
cov                  = 0
func_cov             = 0
code_cov             = 0
ams                  = 0
bhv                  = 0
tcl                  = 0
usim                 = 0
gatesim              = 0
assert               = 1
RUNDIR               = .
SNAPSHOT_DIR         = .
SEED                 = random
verbosity            = "UVM_NONE"
SIM_LOG              = "sim.log"
COV_FILE             =
FUNC_COV_FILE        =
CODE_COV_FILE        =
COMP_COV_OPTS        =
RTL_COMP_OPTS        =
RTL_SIM_OPTS         =
RTL_SIM_COV_OPTS     = "-covmodeldir $(SNAPSHOT_DIR)/cov_work"
WAVES_OPTS           =
SIM_GUI_OPTS         =
IEV_GUI_OPTS         =
COMP_COV_OPTS        =
ASSERT_OPTS          =
RTL_COMP_64BIT       =
RTL_SIM_64BIT        =
TIMEOUT              =
ASSERT_COMP_OPTS     =
ASSERT_SIM_OPTS      =
TB_FILE_LIST         = "$(RUNDIR)/autogen_tb_$(PROJ).f"
DUT_FILE_LIST        = "$(RUNDIR)/autogen_$(PROJ)_dut.f"
SNAPSHOT_LOG         = "$(PROJ)_elaboration.log"
ifeq ($(unit_tb_dir),"UNDEF")
    TOOLS_BIN_DIR    = $(JOBMAN_DEMO_FLOW_PATH)/bin
else
    tb_name          = $(unit_tb_name)
    TOOLS_BIN_DIR    = $(unit_tb_dir)/bin
endif
# end of jobman variables

TOOLS_BIN_DIR               = $(DEMO)/tools/bin
PROJ_BIN_DIR                = $(DEMO)/bin
UVM_TB_DIR                  = $(DEMO)
export WAVES_DIR            = $(JOBMAN_DEMO_FLOW_PATH)/bin/waves
PATH_DIGTOP                 = tb_top.top_testbench.top_gasket
WARNINGS_DIR                = $(WORK)/chip/$(PROJ)/verification/autogen/functional/tools
# gen warnings with jobman
JOBMAN_PROMOTE_WARNINGS     = Y

RTL_TIMING_OPTS             = -nospecify -notimingchecks
test_sv      = $(PROJ)_smoke_test
SIM_LOG                     = sim.log
ELAB_LOG                    = $(PROJ_DV)_elaboration.log
SIM_ERROR_MAX               = 10
ENABLE_XPROP                = N
SIM_OPTS_ADD                =
COMP_OPTS_ADD              =
RANDOM_SEED                 = 1
RAND_OPTION                 = N # set to Y when --rand given on command line
SIMLOGSIZE                  = 10000 # in MB
SIM_RUN                     = -run
WARNMAX                     = 500
AFTER_SCRIPT                = build_reglog
DUT_ONLY                    = N
USE_FIRMWARE                = N
ADDITIONAL_TOPS             =
SKIP_BOM                    = N
ENABLE_XPROF                = N # Performance profiler
REDUCE_CLASSDEP             = -reduce_classdep
UVM_OPTIONS                 =
SNAPSHOT_OPTS               = -R
ENABLE_TCL_SV_UTIL          = Y
# Setup for VPI-related collateral (eg- assertion control utility)
VPI_SV_COMP_OPTS            =
VPI_SV_SIM_OPTS             =
USE_VTIMESCALE              = N # Set default timescale - does not override local timescales
MAX_DELTA_CYCLES            = 1000000
COMBINED_RUN_OPTS           =
XRUN_MULTICORE_COMPILE      = N
MC_MAX_CORES                = 2
NOASSERT                    = N
ASSERT_OPTS=
ASSERT_COMP_OPTS=
ASSERT_SIM_OPTS=
ASSERT_FAIL_LIMIT           = 20
TB_LINT = N
TB_LINT_RULESET =
RUNDIR_ABS_PATH = $(shell realpath $(RUNDIR))

# allow the user to override the lint rule
ifeq ($(TB_LINT_RULESET),)
  TB_LINT_RULESET = $(WORK)/Utilities/DVT/Verissimo_rules/cirrus_basic_custom_ruleset.xml
endif
## Custom Insertions

# 2022_07_13, -cdemarco (NOTE_on_assert_options)
ifeq ($(assert),0) # from CrusMakefile.header, via jobman -noassert (the correct form)
  NOASSERT=Y
endif
ifneq (,$(findstring noassert,$(RTL_COMP_OPTS) $(RTL_COMP_OPTS_ADD))) # accommodate -comp-opts " -noassert", as we have it in test lists (incorrect form)
  NOASSERT=Y
endif

ifeq (Y,$(NOASSERT))
  ASSERT_COMP_OPTS += +define+NOASSERT_SPECIFIED
  ASSERT_COMP_OPTS += -noassert +define+NOASSERT_SPECIFIED
  ASSERT_SIM_OPTS += -noassert
else
  ASSERT_COMP_OPTS += +define+ASSERT_ON

  ASSERT_SIM_OPTS += +ASSERT_ON
  ASSERT_SIM_OPTS += -abvcoveron
  ASSERT_SIM_OPTS += -abvfailurelimit $(ASSERT_FAIL_LIMIT)
  # Note: @assertion fails when used with DCP testcase package - so must be in separate TCL file
  ASSERT_SIM_OPTS += -input $(TOOLS_BIN_DIR)/waves/disable_assertions_on_startup.tcl

  ## AssertDebug (REQUIRES HAVING abv_debug.tcl published in waves)
  ifeq ($(assert_debug),1)
    ASSERT_COMP_OPTS += -abvrecorddebuginfo
    ASSERT_COMP_OPTS += -abvrecordvacuous
    ASSERTIONS_DEBUG_TCL = $(TOOLS_BIN_DIR)/waves/abv_debug.tcl
    ASSERT_SIM_OPTS += "-input $(ASSERTIONS_DEBUG_TCL)"
  endif
endif

# Enables assertions on chip_if_inst.enable_assertions being set
SIM_OPTS_ADD += "-input $(TOOLS_BIN_DIR)/waves/assertion_setup.tcl"

# load dynamic base snapshot
LOAD_DBS                    = N
DBS_NAME                    =
DBS_SYS                     =
DBS_PATH                    = .
SNAPSHOT_DEST               =
SNAPSHOT_PATH               = $(SNAPSHOT_DIR)
ifeq ($(LOAD_DBS),Y)
  SNAPSHOT_PATH             = $(DBS_PATH)
endif

## Custom Insertions

### Including ms.header file
include $(DEMO)/tools/make/ms.header.mk

ifeq ($(BUILD_ERROR_MAX),)
  BUILD_ERROR_MAX           = 10
endif

# 2022_07_13, -cdemarco (see NOTE_on_multicore_compile)
ifeq ($(XRUN_MULTICORE_COMPILE),Y)
  #ifeq ($(single_test),1)
    ifneq ($(runAms),1)
      # Doesn't work with AMS
      COMP_BASE_OPTS += -mccodegen -mcmaxcores $(MC_MAX_CORES)
    endif
  #endif
endif

ifeq ($(UVM_LOG_FORMAT),)
  # Format: FW,CF,HW,HF,IW,AC
  # FW=File Width,CF=Compress file, HW=Hierarchy width, CH=Compress Hier, IW=ID Width, AC=Align Columns
  UVM_LOG_FORMAT            = 28,0,38,0,13,1
endif

SIM_OPTS_ADD += -errormax $(SIM_ERROR_MAX)
ifneq ($(UVM_MAX_QUIT_COUNT),)
  # Set max UVM errors before sim terminates (default is infinity)
  SIM_OPTS_ADD += +UVM_MAX_QUIT_COUNT=$(UVM_MAX_QUIT_COUNT)
endif

ifneq ($(UVM_LOCAL),N)
#COMP_OPTS_ADD += -uvmhome $(WORK)/vip/crus_uvm/custom -uvmaccess -uvmnocdnsextra
  COMP_OPTS_ADD += -uvmhome $(WORK)/vip/crus_uvm/custom -uvmaccess
endif

ifeq ($(WAVES_ACCESS_MODE),)
  # default access mode for single sim runs
  WAVES_ACCESS_MODE = +rwc
  ifeq ($(single_test),0)
    # access mode for regressions
    # access mode of r saves 20% cpu cycles, still allows wavefile generation without recompile
    WAVES_ACCESS_MODE = +rw
  endif
else
  ifeq ($(ms),1)
    # always use +rwc for MS sims, unless overridden
    WAVES_ACCESS_MODE = +rwc
  endif
endif
ifneq ($(WAVES_ACCESS_MODE),)
  COMP_BASE_OPTS += -access $(WAVES_ACCESS_MODE)
endif

# 2020_11_20, -cdemarco (regarding +access+w above)
# write-access is added to the +access setting because the VPI collateral needs this in order
# to write back to SystemVerilog structures (eg- vpi_put_value calls).
# The signal_handler utility provided to improve the jobman timeout binning needs to do that
# to communicate the signal event back to the testbench.

## Manage warning promotions
include $(JOBMAN_DEMO_FLOW_PATH)/make/ProjMakefile.warnings.mk

## Variables related to Formal
JG               = jg
FV_MODULE_NAME   =
FV_TIME          =
formal           =

# Gates setup done here
include $(JOBMAN_DEMO_FLOW_PATH)/make/ProjMakefile.gates.mk

ifeq ($(DUT_ONLY),Y)
  COMP_OPTS_ADD += +define+DUT_ONLY
endif

# 2023_05_08, -cdemarco (see NOTE_on_tb_lint)
ifneq ($(TB_LINT),Y)
  ifneq (,$(findstring JobmanCPF_en,$(RTL_COMP_OPTS)))
    LPS_CPF = -lps_pmode -lps_replay_comb_always -lps_dbc -lps_cpf $(TOOLS_BIN_DIR)/tb.cpf -lps_iso_verbose -lps_isofilter_verbose -lps_isoruleopt_warn -lps_verbose 4 -lps_psn_verbose 4 -lps_model_verbose 4 -lps_implicit_pso -lps_bind_aon -lps_ams_sim +define+CPF_UPF
  endif
endif

TB_LINT_COMP_OPTS=
ifeq (Y,$(TB_LINT))
  TB_LINT_COMP_OPTS += +define+TB_LINT
endif

# Override coverage file names from CrusMakefile.header
ifeq    ($(cov),1)
    COV_FILE = $(TOOLS_BIN_DIR)/tbname.ccf
    COMP_COV_OPTS  =  -covfile $(COV_FILE)
endif
ifeq    ($(func_cov),1)
    FUNC_COV_FILE = $(TOOLS_BIN_DIR)/demo_func.ccf
    COMP_COV_OPTS  =  -covfile $(FUNC_COV_FILE)
endif
ifeq    ($(code_cov),1)
    CODE_COV_FILE = $(TOOLS_BIN_DIR)/demo_code.ccf
    COMP_COV_OPTS  =  -covfile $(CODE_COV_FILE)
endif

VERDI_PLI_OPTS =

# TBFIXME REINSTATE +ncgateloopwarn  \
# TBFIXME REINSTATE +nclicq \
#

ifneq ($(LOAD_DBS),Y)
# if the user has specified a sv_cfg to use, then use it, otherwise pick the default (<PROJ>_dms_tb_cfg.sv)
# ifneq ($(ms),1)
 ifneq ($(sv_cfg),)
  COMP_BASE_OPTS += -compcnfg $(DEMO)/ms/sv_cfg/$(sv_cfg).sv -top $(sv_cfg)
  VERDI_TOP = $(DEMO)/ms/sv_cfg/$(sv_cfg).sv -top $(sv_cfg)
 else
  COMP_BASE_OPTS += -compcnfg $(DEMO)/tb/base/demo_dms_tb_cfg.sv -top demo_dms_tb_cfg
  VERDI_TOP = $(DEMO)/tb/base/demo_dms_tb_cfg.sv -top demo_dms_tb_cfg
 endif
endif
# else
#   COMP_BASE_OPTS += -top tb_top
# endif

ifneq ($(USE_VTIMESCALE),Y)
  COMP_BASE_OPTS += +xmoverride_timescale +xmtimescale+1ns/1fs
else
  COMP_BASE_OPTS += -vtimescale 1ns/1ps
endif

# 2020_08_18, -cdemarco (see NOTE_on_debug_for_includes)
debug_includes=0
ifeq ($(debug_includes),1)
  COMP_BASE_OPTS += -parseinfo include -messages
endif

ifeq ($(gui),1)
  COMP_OPTS_ADD += -classlinedebug -uvmlinedebug
  SIM_GUI_OPTS = "-gui -access +rwc"
endif

ifeq ($(ENABLE_LINEDEBUG),Y)
  COMP_BASE_OPTS += -linedebug
endif

# when this is to load the dynamic snapshot, don't specify the source files again
ifeq ($(LOAD_DBS),Y)
  FILE_LISTS =
  SNAPSHOT_DEST = $(SNAPSHOT_DIR)/INCA_libs_incr
else
  FILE_LISTS =  -f $(TB_FILE_LIST)
  SNAPSHOT_DEST = $(SNAPSHOT_DIR)/INCA_libs
endif

ifneq ($(DBS_NAME),)
  DBS_NAME_UPPER = $(shell echo $(DBS_NAME) | tr a-z A-Z)
  ifeq ($(DBS_SYS),Y)
    COMP_BASE_OPTS += +define+ENABLE_DTL_SYS_$(DBS_NAME_UPPER)
    COMP_BASE_OPTS += +define+TB_NO_VPI_END_OF_SIM_CB
  else
   COMP_BASE_OPTS += +define+ENABLE_DTL_$(DBS_NAME_UPPER)
   COMP_BASE_OPTS += +define+TB_NO_VPI_END_OF_SIM_CB
  endif
endif

# waves options
ifneq ($(tcl), 0)
    # -w 'x y' can be used to specify multiple TCL files
    WAVES_OPTS += " $(foreach wave,$(tcl),-input $(TOOLS_BIN_DIR)/waves/$(wave).tcl)"
endif

ifneq ($(filter verisium% vdebug%, indago% $(tcl)),)
  VERISIUM_MODE=verisium_pp
  ifeq ($(gui),1)
    VERISIUM_MODE = verisium_interactive
  endif
  COMP_BASE_OPTS += -debug_opts $(VERISIUM_MODE)
  SIM_OPTS_ADD   += -debug_opts $(VERISIUM_MODE) +vwdb+shm2vwdb=1
endif

# 2024_05_20, -cdemarco (see NOTE_on_disable_alcomb_ext_opt)

COMP_BASE_OPTS += $(REDUCE_CLASSDEP) \
                -status \
                -64bit \
                -sysv_ext .sv,.v,.def,.svh,.vh \
                -disable_alcomb_ext_opt \
                $(RTL_COMP_OPTS) \
                -parseinfo include \
                $(RTL_COMP_64BIT) \
                -vpicompat 1800v2005 \
                $(VPI_SV_COMP_OPTS) \
                $(TB_LINT_COMP_OPTS) \
                $(FILE_LISTS) \
                +libext+.v \
                $(RTL_TIMING_OPTS) \
                -uvm $(UVM_OPTIONS) \
                +RUNDIR=$(RUNDIR) \
                $(COMP_OPTS_ADD) \
                $(ADDITIONAL_TOPS) \
                $(WAVES_OPTS) \
                +define+NOCOMPILE_SVA \
                +define+NC_SIM \
                +define+NO_SRC_MEMORY_FLUSH \
                $(ASSERT_COMP_OPTS) \
                +define+CUVM_PARENT_TYPE=uvm_object \
                +define+UVM_OBJECT_MUST_HAVE_CONSTRUCTOR \
                +define+UVM_REG_NO_INDIVIDUAL_FIELD_ACCESS \
                -xmlibdirname $(SNAPSHOT_DEST) \
                $(VERDI_PLI_OPTS)

ifneq ($(SEED),random)
  RANDOM_SEED = $(SEED)
else
  ifeq ($(RAND_OPTION),Y)
    # override -seed option if --rand given
    RANDOM_SEED = $(strip $(shell od -vAn -N4 -td4 < /dev/urandom))
  endif
endif

# Random initialization of specified memories, hierarchy
ifneq (,$(filter 0 1 R,$(RAND_INIT_RAMS) $(RAND_INIT_ROMS) $(RAND_INIT_ALL)))
  SIM_OPTS_ADD += -xminit_file rand_init.txt
  ifneq ($(RAND_INIT_RAMS),)
    ifeq ($(RAND_INIT_RAMS),R)
      RAM_INIT_VALUE = rand_2state:$(RANDOM_SEED)
    else # 0,1
      RAM_INIT_VALUE = $(RAND_INIT_RAMS)
    endif
    RAND_INIT_LIST = $(PATH_DIGTOP).path-to-ram1=$(RAM_INIT_VALUE) \
                     $(PATH_DIGTOP).path-to-ram2=$(RAM_INIT_VALUE)
  endif
  ifneq ($(RAND_INIT_ROMS),)
    ifeq ($(RAND_INIT_ROMS),R)
      ROM_INIT_VALUE = rand_2state:$(RANDOM_SEED)
    else # 0,1
      ROM_INIT_VALUE = $(RAND_INIT_ROMS)
    endif
    RAND_INIT_LIST += $(PATH_DIGTOP).path-to-rom1=$(ROM_INIT_VALUE) \
                      $(PATH_DIGTOP).path-to-rom2=$(ROM_INIT_VALUE)
  endif
  ifneq ($(RAND_INIT_ALL),)
    ifeq ($(RAND_INIT_ALL),R)
      ALL_INIT_VALUE = rand_2state:$(RANDOM_SEED)
    else # 0,1
      ALL_INIT_VALUE = $(RAND_INIT_ALL)
    endif
    RAND_INIT_LIST += $(PATH_DIGTOP)=$(ALL_INIT_VALUE)
  endif
endif

ifeq ($(word 1,$(ENABLE_XPROF)),Y)
  COMP_BASE_OPTS += -xprof
endif

ifeq ($(cov),1)
# Delete prior coverage directory if coverage is regenerated
  ifeq ($(single_test),1)
    SIM_OPTS_ADD += -covoverwrite
  endif
endif

SINGLE_COMP_OPTS = $(COMP_BASE_OPTS) \
                   $(MS_ELAB_OPTS) \
                   $(COMP_COV_OPTS) \
                   -licqueue \
                   $(GATE_TIMING_OPTS) \
                   $(GATE_ELAB_BASE_OPTS) \
                   $(GATE_COMP_OPTS) \
                   $(GATE_ELAB_OPTS)

COMP_OPTS = $(SINGLE_COMP_OPTS) \
           -c \
           -l $(SNAPSHOT_LOG) \
           -errormax $(BUILD_ERROR_MAX) \

UVM_TESTNAME_LIST = $(filter +UVM_TESTNAME=%, $(RTL_SIM_OPTS))
RTL_SIM_OPTS_FILTERED = $(filter-out +UVM_TESTNAME=%, $(RTL_SIM_OPTS))

ifeq ($(ENABLE_TCL_SV_UTIL),Y)
  SIM_OPTS_ADD	+= -input @'set sv_reg_util_path tb_top.m_tsv_if; source $(WORK)/vip/crus_tcl_sv_util_pkg/src/tcl/crus_tcl_sv_util.tcl'
endif

SINGLE_SIM_OPTS = +UVM_VERBOSITY=$(verbosity) \
                  -status -sysv_ext .sv,.v,.def,.svh,.vh -64bit \
                  $(VERDI_PLI_OPTS) \
                  $(VPI_SV_SIM_OPTS) \
                  $(word 1, $(UVM_TESTNAME_LIST)) \
                  +UVM_LOG_FORMAT=$(UVM_LOG_FORMAT) \
                  +FILE_PREFIX=tbname \
									+SIMLOGSIZE=$(SIMLOGSIZE) \
                  +RUNDIR=$(RUNDIR) \
                  -xceligen on=1903 -xceligen seed_only_rand=1 -xceligen process_alternate_rng=1 -xceligen ignore_worklib_name=1 \
                  -licqueue $(WAVES_OPTS) \
                  -svseed $(RANDOM_SEED) \
                  $(SIM_OPTS_ADD) \
                  $(SIM_GUI_OPTS) \
                  $(ASSERT_SIM_OPTS) \
                  $(RTL_SIM_OPTS_FILTERED) \
                  $(RTL_SIM_64BIT) \
                  $(MS_SIM_OPTS) \
                  +BINDIR=$(PROJ_BIN_DIR) \
                  $(GATE_SIM_OPTS) \
                  $(RTL_SIM_COV_OPTS)

# Add default UVM_TESTNAME if it has not been manually overridden
ifeq ($(findstring +UVM_TESTNAME=, $(RTL_SIM_OPTS)),)
  SINGLE_SIM_OPTS += +UVM_TESTNAME=$(test_sv)
endif

ifeq ($(ENABLE_XPROP),Y)
  COMP_BASE_OPTS += -xfile $(JOBMAN_DEMO_FLOW_PATH)/bin/xfile_options.txt -ENABLE_XP_DEBUG_CODE
  SINGLE_SIM_OPTS     += -xverbose
  SINGLE_SIM_OPTS     += +tcl+$(JOBMAN_DEMO_FLOW_PATH)/bin/waves/xprop.tcl
endif

ifneq ($(MAX_DELTA_CYCLES),0)
# Terminates sim when zero-delay infinite loop detected
  SINGLE_SIM_OPTS += -input @'stop -delta $(MAX_DELTA_CYCLES) -timestep -delbreak 1 -execFile $(DEMO)/tools/bin/delta_cycle_kill.tcl'
endif

SIM_OPTS =  $(SINGLE_SIM_OPTS) \
  -xmlibdirname $(SNAPSHOT_DIR)/INCA_libs \
  $(SNAPSHOT_OPTS) \
  -l $(SIM_LOG) \

SINGLE_RUN_OPTS =   $(SINGLE_COMP_OPTS) \
                    $(SINGLE_SIM_OPTS) \
                    $(COMBINED_RUN_OPTS) \
                    -debugScript debugScript \
                    -l $(SIM_LOG)

# add switches to load the snapshot
ifeq ($(LOAD_DBS),Y)
  ifeq ($(DBS_SYS),Y)
    DTS_PKG = $(DV_SYS)/sequences/demo_sys_dtl_$(DBS_NAME)_pkg.sv
    DTS_INCDIR = -incdir $(DV_SYS)/sequences
  else
    DTS_PKG = $(DEMO)/sequences/demo_dtl_$(DBS_NAME)_pkg.sv
    DTS_INCDIR = -incdir $(DEMO)/sequences
  endif
  SINGLE_RUN_OPTS += +incdir+$(DEMO)/tb/includes $(DEMO)/tb/includes/demo_defines.sv \
                     $(DTS_PKG) $(DTS_INCDIR) \
                     -dbssnap $(DBS_NAME) \
                     -dbsname initdbs@$(DBS_PATH)/INCA_libs \
                     -uvmnoautocompile \
                     -process_save \
                     -cds_alternate_tmpdir $(DBS_PATH)/libdir
endif

UVM_PKG_DIR = $(shell echo $$UVM_LIB | perl -e 'while(<>) {if (s/\/lib/\/src/) {print;}}')

VERICOM_OPTS = +incdir+$(DEMO)/tb/includes $(DEMO)/tb/base/tb_top.sv $(DEMO)/tb/base/demo_instance.v $(VERDI_TOP) -sv -ams -ssy -ssv -ssz -f $(DUT_FILE_LIST)
VERDI_OPTS = -lib work -ssf $(waves_dir)/waves.fsdb

ifneq (,$(findstring -64bit,$(COMP_BASE_OPTS)))
  mode_64bit = 1
endif

# 2020_11_17, -cdemarco
# variable definitions for inclusion in comp-opts and sim-opts and related to building lib_vpi.so are included from vpi.header.mk
# The include needs to be after the above assignment to the mode_64bit, or else the wrong sense of which libraries to link against
# is inferred (32-bit vs 64-bit). The adjustment of VPI-related make targets for DUT_ONLY=Y is moved into the include file.
include $(DEMO)/tools/make/vpi.header.mk

#####################################################

##############################
## Project Make header end
##############################

# ----------------------------------------
# 2020_08_18, -cdemarco (NOTE_on_debug_for_includes)
# ----------------------------------------
# This provides a means to debug `includes from the perspective of messages added
# to the elaboration.log. Those will identify from where a file is taken to fulfull
# a `include and which file is doing the `include itself.
# Use the following command to extract these for debug:
# grep -P '^Include:' ${PROJ}_elaboration.log | /bin/sort -V | perl -lpe '$_=~s/\S+\s+\K\((.+?)\)/,from: $1/;' | column -t -s ',' | gvim -

# ----------------------------------------
# 2022_07_13, -cdemarco (NOTE_on_multicore_compile)
# ----------------------------------------
# Multicore compile is active by default, but can be disabled with custom option --no_mc_compile.
# When active, a max-core limit of 2 is the default, as this gives the greatest impact to build
# time improvement (about 20%) with diminishing return thereafter. This default can be changed
# with custom option -mc_max_cores N, for N=3,4,5,etc.
# The multicore compile is enabled for single-test, but also permitted in regression(LSF) without
# a core-reservation, as Jeff Elam considers the compile times to be short and of low farm-impact
# Therefore, no distinction for multicore compile is made for single_test vs regression.
# However, it remains inactive in AMS, as it was earlier determined not to work for AMS tests.

# ----------------------------------------
# 2022_07_13, -cdemarco (NOTE_on_assert_options)
# ----------------------------------------
# The assertion control options are revised to address a few issues which are summarized below:
#
# issue-1:
# An alternative usage of -noassert started to appear in VanHalen test lists. Normally, we expect
# the jobman -assert option to be used, but we've also started seeing it passed as a compile option
# with -comp-opts " -noassert". While this is sufficient to get the option propgated to the xrun
# compile call (xmvlog/xmelab), the Makefile is no longer aware of it. So, an additional make
# variable (purely internal) called NOASSERT is evaluated Y/N based on the above two usage forms.
# After this variable is resolved, then it is referenced in a subsequent step to setup additional
# options on COMP_BASE_OPTS via ASSERT_COMP_OPTS and on SINGLE_SIM_OPTS via ASSERT_SIM_OPTS,
# whether to add the -noassert switch to xcelium or further -abv options to xcelium.
#
# issue-2:
# With the above usage in -comp-opts, the SVA control didn't know that -noassert was in effect
# since the compile is a separate step, and the -noassert option isn't repeated in the xmsim
# call when passed in a -comp-opts string (although the native "jobman -noassert" option set up
# the option on both xmvlog and xmsim). So, in order to ensure that the SVA-control utility
# knows about it, we instrument the additional +define+NOASSERT_SPECIFIED which
# crus_assertion_control will look for.
#
# issue-3:
# ASSERT_OPTS is now split out to ASSERT_COMP_OPTS and ASSERT_SIM_OPTS now for better readability
# concerning which of hyphenated abv options are build options versus which are sim options.
# This overrides and clears ASSERT_OPTS from CrusMakefile.header and removes -assert from the
# command line to avoid issues with PSL assertions (in keeping with this step earlier).

# ----------------------------------------
# 2023_05_08, -cdemarco (NOTE_on_tb_lint)
# ----------------------------------------
# Some of the -lps options associated with CPF are not accommodated by the AMIQ's compiler
# when running the Verissimo TB-linter.
#
# Those will be filtered out of the build when the run is instrumented for linting
# (jobman -T run_tb_lint -t tb_lint --tb_lint -clean)
#
# There are also some statments in the SystemVerilog that need to be `ifdef'ed out as well
# (with +define+TB_LINT) when running Verissimo, since the existing compile waiver capability
# doesn't handle some cases (eg- nettype wreal1driver wreal in the vanhalen_type_pkg).
# This is instrumented by by populating TB_LINT_COMP_OPTS onto COMP_BASE_OPTS in the case of
# running the linter.
#
#
# ----------------------------------------
# Notes on random seed generation
# ----------------------------------------
# For single-tests:
#  - jobman leaves the SEED assigned to the default value of "random" (string literal)
#  - RANDOM_SEED starts at default of 1
#  - Set RAND_OPTION=Y to get seed to default to random value
# if (jobman -seed ARG) is given (regardless of whether the --rand option is given)
#  - jobman updates $(SEED) to the value from -seed VALUE
#  - RANDOM_SEED is assigned from $(SEED)
#  - xcelium gets -svseed $(RANDOM_SEED) with RANDOM_SEED=$(SEED)
# else if --rand is given without -seed VALUE
#  - RANDOM_SEED is assigned from /dev/urandom
#  - xcelium gets -svseed $(RANDOM_SEED) having a random value
# else neither --rand nor -seed VALUE is given
#  - the default RANDOM_SEED=1 is not altered
#  - xcelium gets -svseed $(RANDOM_SEED) with RANDOM_SEED=1
#
# For regressions:
#  - jobman updates the SEED variable with a randomly generated value
#  - RANDOM_SEED is assigned from $(SEED)
#  - xcelium gets -svseed $(RANDOM_SEED) having a random value
#

# ----------------------------------------
# 2024_05_20, -cdemarco (NOTE_on_disable_alcomb_ext_opt)
# ----------------------------------------
# Ported from //fletch/main back the //dv_dev_tb/main:
# The -disable_alcomb_ext_opt switch was added to the build to disable optimizations which were
# found giving rise to a considerable build-time increase on xcelium/23.03.001 (compile + elab),
# compared with earlier versions such as xceliumagile/22.12.071.
# This is summarized in the following tracker: https://tracker.cirrus.com/browse/VERIAT-1870.
# The switch was added at the time that Fletch was transitioned to xcelium/23.03.001 on
# //fletch/main/setup/wsenv#24 (CL:2998535) published to #734.
# Therefore, this switch is added to prevent xcelium/23.03.001 from causing a smoke time
# increase.
