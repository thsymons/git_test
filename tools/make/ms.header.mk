#MS Header
#############
# Command line options:
#-make-opts "ms=1 config=config_boost"  = Run with config_boost netlist from static netlist directory and use default connect rules and spectre opts
#-make-opts "ms=1 config=config_boost stop=1m"  = Run as above but for only 1ms
#-make-opts "ms=1 config=config_spectre cr=cr_spectre"  = Run as above but use cr_spectre.scs for connect rules
#-make-opts "ms=1 netlist=1 config=config_spectre"  = Run as above but dynamically generate the new netlist and put it in the build area.

###AMS Netlisting options
### Define ms default
# ms=0 - Using existing BHV folder to run DMS sims
# ms=1 - new UNL flow to run AMS
ms               ?= 0

###Default CELL to be used for netlisting in DMS or AMS
##set it to 'top_gasket' if netlisting needs to be from top_gasket level
##set to 'tb_top' if netlisting needs to be from chip TB top
LIB              ?= $(PROJ)                 # for unit-level tb, change this to $PROJ_subsystem
CELL             ?= top
config           ?= config_sv

#####################
# Check defaults
#####################
MISSING_INFO_MSG = ERROR: The LIB/CELL/config variables must be set in ProjectMakeFile.header
ifndef config
  $(error $(MISSING_INFO_MSG) (Missing config) )
endif
ifndef LIB
  $(error $(MISSING_INFO_MSG) (Missing LIB) )
endif
ifndef CELL
  $(error $(MISSING_INFO_MSG) (Missing CELL) )
endif
#####################
##Directory Defaults:
#####################
## FIXME MS_DIR            ?= $(VERIFICATION)/chip/functional/tb/ms
MS_DIR            ?= $(DEMO)/ms
SPECTRE_DIR       ?= $(MS_DIR)/spectre
CONNECT_RULES_DIR ?= $(MS_DIR)/connect_rules
NETLIST_DIR       ?= $(WORK)/chip/$(PROJ)/netlist

# work around the issue that there is currently no parameter available
# to consistently point to the build folder
ifeq ($(RUNDIR),.)
  BUILDIR = $(SNAPSHOT_DIR)
else
  BUILDIR = $(RUNDIR)
endif

RNM_CONFIG        ?= config_sv
#dotf or bom
UNL_FILE_OPTS    ?= -b compile_ams
#UNL_FILE_OPTS ?= -b <config> e.g. -b unl # this runs bom $PROJ_NAME -c unl
UNL_REBIND_OPTS  ?= -p tb_top.top_testbench.top_gasket
##################################################################
#Control Defaults (intended to be overriden from the command line:
##################################################################
#Clean up variables so the compare works cleanly
c1 := $(strip $(config))
c2 := $(strip $(RNM_CONFIG))
ifeq ($(c1), $(c2))
$(info (ms.header) config is set to $(c1) which matches the RNM_CONFIG - Using DMS command line)
  runAms = 0
else
$(info (ms.header) config is set to $(c1) which does not match RNM_CONFIG ($(c2)) - Using AMS command line)
  runAms = 1
endif

mdl               ?= spiceModels
cr                ?= cr_$(PROJ)
optsfile          ?= amsControlSpectre
spectre_args      ?= ++aps
errpreset         ?= liberal

threads           ?= lsf #Inherit threads from LSF
maxiters          ?= 5
stop              ?= 10m
DEFAULT_TRAN_ARGS ?= d2atimetol=1e-15 annotate=estimated compression=yes write="spectre.ic" writefinal="spectre.fc" annotate=status

###################################################
COMP_BASE_OPTS   += -nettype_port_relax  -rnm_tech  -dms_perf
###################################################

###################################################
#Are we running a MS sim? If so build the options
###################################################
ifeq ($(ms),1)
$(info ########################)
$(info #Building MS Environment)
$(info ########################)
#Work out netlist directory - always use project area rather than sim area
SIM_NET_DIR ?= $(NETLIST_DIR)/$(CELL)/$(config)

#Build MS_SIM_OPTS / MS_NETLIST_FILES and SPECTRE_TRANS
#Based on irunArgs from an MS sim
MS_ELAB_OPTS := -amspartinfo partition.info -rnm_partinfo
MS_ELAB_OPTS += -modelincdir $(WORK)/cadence
#Detailed discipline resolution
ifneq ($(no_dres), 1)
MS_ELAB_OPTS += -dresolution
endif

#Are we running an AMS Sim?
ifeq ($(runAms), 1)
#Dump connect rule information into ams_ieinfo.log
MS_ELAB_OPTS += -ieinfo
MS_ELAB_OPTS += -amsdropt -spectre_args "+mts"
MS_ELAB_OPTS += -xmerror CUSDDSN
MS_ELAB_OPTS += -xmerror CUSTSNE
MS_ELAB_OPTS += -xmwarn CUVMMP
# Debug the elaboration?
ifeq ($(msdebug), elab)
$(info ##########################)
$(info #MS Elaboration debug mode)
$(info ##########################)
MS_ELAB_OPTS += +wreal_info +dr_info
endif
#Defaults
MS_ELAB_OPTS += $(SPECTRE_DIR)/$(mdl).scs
MS_ELAB_OPTS += $(SPECTRE_DIR)/$(optsfile).scs
MS_ELAB_OPTS += -simcompatible_ams spectre
MS_ELAB_OPTS += $(CONNECT_RULES_DIR)/$(cr).scs
#MS_OPTS += $(RUNDIR)/tran.scs

#Technically default but shouldn't upset anything
MS_SIM_OPTS := -simcompatible_ams spectre

# Debug the sim?
ifeq ($(msdebug), sim)
$(info ##################)
$(info #MS Sim debug mode)
$(info ##################)
MS_SIM_OPTS += -linedebug -profile
spectre_args += +diagnose
endif
MS_SIM_OPTS += -spectre_args \"+lqt 0 +mt=$(threads) $(spectre_args) -format psfxl\"
endif

SPECTRE_TRANS ?= tran tran stop=$(stop) maxiters=$(maxiters) errpreset=$(errpreset) $(DEFAULT_TRAN_ARGS)
endif #ms
