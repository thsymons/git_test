##############################
## Project Make gates begin
##############################
# gate_timing_corner_suffix: zero, unit, typ, cworst, cbest
# GATES_CORNER_NAME
# GATES_CORNER_VOLTAGE (deprecated)
# GATES_CORNER_LOAD (deprecated)

GATE_COMP_OPTS =
GATE_SIM_OPTS =
GATESIM_PWR_AWARE           = N
LPS_CPF                     =
LPS_CPF_GATES		            =
JOBMAN_RTL_GATES_CPF_EN	    = 1

COMP_BASE_OPTS += $(LPS_CPF)

# assume zero delay is requested when no corners are supplied and gatesim is enabled
zero_delay                  = 1
# assume typ corner type is requested by default
gate_timing_corner_suffix   = typ
# variable for no sdf when gates are on - to avoid or / filter logic
gate_no_sdf                 = 0
# location for sdf.cmd file for compile with corners in gatesim : one sdf.cmd file per corner
sdf_cmd                     = "$(RUNDIR)/sdf.cmd"
IGNORE_TIMING_FILE          = "$(TOOLS_BIN_DIR)/ignore_timing_check.lst"
IGNORE_TIMING_OPTS1         = "+nospecify"
IGNORE_TIMING_OPTS2         = "+notimingchecks"

ifeq ($(gatesim),1)

  RTL_TIMING_OPTS           =
  GATE_COMP_OPTS           += +define+DISABLE_ABV
  GATE_COMP_OPTS           += +define+GATE_SIM+GATESIMS+GATE_SIMS
  GATE_ELAB_BASE_OPTS      += -sdf_verbose
  COMP_BASE_OPTS += $(LPS_CPF)
  COMP_BASE_OPTS += $(LPS_CPF_GATES)
  ifneq (,$(findstring JobmanCPF_en,$(RTL_COMP_OPTS)))
    LPS_CPF_GATES 	    = -lps_iso_off
    export JOBMAN_RTL_GATES_CPF_EN   = 0
  endif
  ifeq ($(GATESIM_PWR_AWARE),Y)
    GATE_COMP_OPTS         += +define+GATESIM_PWR_AWARE+ARM_POWER_AWARE+POWER_PINS
  endif

  # Add to comp opts for debug
  GATE_COMP_OPTS += +define+GATE_TIMING_CORNER_SUFFIX=$(gate_timing_corner_suffix)

  ifeq ($(gate_timing_corner_suffix), zero)
      gate_no_sdf = 1
      GATE_SIM_OPTS += +gate_no_sdf
  endif
  ifeq ($(gate_timing_corner_suffix), unit)
      gate_no_sdf = 1
      GATE_SIM_OPTS += +gate_no_sdf
  endif

  ifeq ($(gate_no_sdf),1)
      GATE_COMP_OPTS              = $(BITMODE) +define+no_warning +define+no_warnings +define+DISABLE_ABV +define+GATES +define+GATESIM +define+NTC +define+RECREM
      GATE_ADD_DELAY_TFILE        =
  else
      GATE_COMP_OPTS              = $(BITMODE) +define+no_warning +define+no_warnings +define+DISABLE_ABV +define+GATES +define+GATESIM +define+NTC +define+RECREM -negdelay -ntc_level 3
      GATE_ADD_DELAY_TFILE        =
      GATE_TIMING_OPTS            = -sdf_cmd_file $(sdf_cmd) -tfile $(IGNORE_TIMING_FILE)
      # Variable for Gates Corner
      GATES_CORNER_NAME           = $(corner_name)
      GATE_SIM_OPTS               += +GATES_CORNER_NAME=$(GATES_CORNER_NAME)
      GATE_SIM_OPTS               += +GATES_CORNER_SUFFIX=$(gate_timing_corner_suffix)
      # Add to comp opts for debug
      GATE_COMP_OPTS              += +define+GATES_CORNER_NAME=$(GATES_CORNER_NAME)
  endif
  ifeq ($(GATES_CORNER_NAME),cbest)
    GATE_COMP_OPTS              += +define+GATES_CBEST
    GATE_ELAB_OPTS               = -mindelays
  endif
  ifeq ($(GATES_CORNER_NAME),typ)
      ifeq ($(delay_setting),min)
        GATE_ELAB_OPTS           = -mindelays
      else
        GATE_ELAB_OPTS           = -maxdelays
      endif
  endif
  ifeq ($(gate_timing_corner_suffix),zero)
    # +delay_mode_zero not needed with -add_seq_delay.  Also allows delays in code to not be zeroed.
    GATE_ELAB_OPTS               = -add_seq_delay 100ps
  endif
  ifeq ($(gate_timing_corner_suffix),unit)
    GATE_ELAB_OPTS               = -seq_udp_delay 100ps +delay_mode_unit
  endif
  ifeq ($(gate_timing_corner_suffix),cworst)
    GATE_COMP_OPTS              += +define+GATES_CWORST
    GATE_ELAB_OPTS               = -maxdelays
  endif
  ifeq ($(gate_timing_corner_suffix), zero)
    gate_no_sdf = 1
  endif
  ifeq ($(gate_timing_corner_suffix), unit)
    gate_no_sdf = 1
  endif
  IGNORE_TIMING_OPTS1=" "
  IGNORE_TIMING_OPTS2=" "
  ifeq ($(gate_no_sdf),1)
      GATE_TIMING_OPTS   =
      GATE_COMP_OPTS     =  +define+no_warning +define+no_warnings +define+GATES  +define+GATESIM   +define+NTC +define+RECREM $(GATE_MEMORY_HACK_OPTS) $(GATE_COMP_USER_OPTS) -nospecify -seq_udp_delay 100ps
  else
    GATE_COMP_OPTS       =  -64bit +define+no_warning +define+no_warnings  +define+GATES   +define+GATESIM  +define+NTC +define+RECREM $(GATE_MEMORY_HACK_OPTS) $(GATE_COMP_USER_OPTS)
    GATE_ELAB_BASE_OPTS  = -rnm_tech +define+GATESIM +define+NTC +define+RECREM $(GATE_MEMORY_HACK_OPTS) $(GATE_ELAB_USER_OPTS)
    GATE_SIM_OPTS        = -64bit $(GATE_SIM_USER_OPTS)
    GATE_TIMING_OPTS     = -sdf_cmd_file $(sdf_cmd) -tfile $(IGNORE_TIMING_FILE)
  endif

  ifeq ($(gate_timing_corner_suffix),min)
    GATE_ELAB_OPTS               = -mindelays $(GATE_ELAB_BASE_OPTS)
  endif
  ifeq ($(gate_timing_corner_suffix),cbest)
    GATE_ELAB_OPTS               = -mindelays $(GATE_ELAB_BASE_OPTS)
  endif
  ifeq ($(gate_timing_corner_suffix),rcbest)
    GATE_ELAB_OPTS               = -mindelays $(GATE_ELAB_BASE_OPTS)
  endif
  ifeq ($(gate_timing_corner_suffix),typ)
    GATE_ELAB_OPTS               = -mindelays $(GATE_ELAB_BASE_OPTS)
  endif
  ifeq ($(gate_timing_corner_suffix),max)
    GATE_ELAB_OPTS               = -maxdelays $(GATE_ELAB_BASE_OPTS)
  endif
  ifeq ($(gate_timing_corner_suffix),cworst)
    GATE_ELAB_OPTS               = -maxdelays $(GATE_ELAB_BASE_OPTS)
  endif
  ifeq ($(gate_timing_corner_suffix),rcworst)
    GATE_ELAB_OPTS               = -maxdelays $(GATE_ELAB_BASE_OPTS)
  endif
  ifeq ($(gate_timing_corner_suffix),zero)
    GATE_ELAB_OPTS               = -seq_udp_delay 100ps +delay_mode_zero
  endif
  ifeq ($(gate_timing_corner_suffix),unit)
    GATE_ELAB_OPTS               = -seq_udp_delay 100ps +delay_mode_unit
  endif

  ifneq (,$(findstring JobmanCPF_en,$(RTL_COMP_OPTS)))
    LPS_CPF_GATES       = -lps_iso_off -lps_rtn_off
    export JOBMAN_RTL_GATES_CPF_EN   = 0
  endif
else
  ifneq (,$(findstring JobmanCPF_en,$(RTL_COMP_OPTS)))
    export JOBMAN_RTL_GATES_CPF_EN   = 1
  endif
endif

##############################
## Project Make gates end
##############################
