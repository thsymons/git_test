# VPI setup for SVA control utility

# 2021_04_02, -cdemarco
# following are defaults for the VPI collateral if not setup from the ProjMakefile.header which
# includes this file. This allows these to be set at ProjMakefile.header level for the project.
ifeq (,$(ENABLE_LIB_VPI))
  ENABLE_LIB_VPI=Y
endif
ifeq (,$(ENABLE_SVA_CONTROL))
  ENABLE_SVA_CONTROL=Y
endif
ifeq (,$(ENABLE_CRUS_REGEX))
  ENABLE_CRUS_REGEX=Y
endif
ifeq (,$(ENABLE_CRUS_DPI))
  ENABLE_CRUS_DPI=Y
endif
ifeq (,$(ENABLE_SIGNAL_HANDLER))
  ENABLE_SIGNAL_HANDLER=Y
endif

# 2021_04_06, -cdemarco (see NOTE_2)
ifeq (,$(REDEFINE_ASSERTION_CONTROL))
  REDEFINE_ASSERTION_CONTROL=Y
endif

# 2021_07_16, -cdemarco (see NOTE_4)
ifeq (,$(RANDOM_CALL_INVOKES_OBJ_RANDOMIZE))
  RANDOM_CALL_INVOKES_OBJ_RANDOMIZE=Y
endif

ifeq (,$(RANDOM_CALL_INVOKES_STATIC_ERROR))
  RANDOM_CALL_INVOKES_STATIC_ERROR=N
endif

ifeq (,$(RANDOM_CALL_INVOKES_DYNAMIC_ERROR))
  RANDOM_CALL_INVOKES_DYNAMIC_ERROR=N
endif

ifeq (,$(REDEFINE_RANDOM_CALL))
ifneq (,$(or $(findstring Y,$(RANDOM_CALL_INVOKES_OBJ_RANDOMIZE)),$(findstring Y,$(RANDOM_CALL_INVOKES_STATIC_ERROR)),$(findstring Y,$(RANDOM_CALL_INVOKES_DYNAMIC_ERROR))))
  REDEFINE_RANDOM_CALL=Y
else
  REDEFINE_RANDOM_CALL=N
endif
endif

PCRE:=/tools/site/linux/pcre
PCRE32=$(PCRE)/10.31_gcc4.8_32bit
PCRE64=$(PCRE)/10.31_gcc4.8_64bit

# 2021_04_02, -cdemarco
# Remove all VPI-related utils for dut_only.
# This is also handled in the condition include of this file, but this is a double safeguard.
ifeq ($(DUT_ONLY),Y)
  ENABLE_LIB_VPI=N
endif

# 2021_04_02, -cdemarco
# If no lib_vpi build requested, then also remove the util support that needs it.
# Else, if all utils are deselected, then also opt out of the lib_vpi build.
ifneq ($(ENABLE_LIB_VPI),Y)
  ENABLE_SVA_CONTROL    = N
  ENABLE_CRUS_REGEX     = N
  ENABLE_CRUS_DPI       = N
  ENABLE_SIGNAL_HANDLER = N
else
  ifneq ($(ENABLE_SVA_CONTROL),Y)
  ifneq ($(ENABLE_CRUS_REGEX),Y)
  ifneq ($(ENABLE_CRUS_DPI),Y)
  ifneq ($(ENABLE_SIGNAL_HANDLER),Y)
    ENABLE_LIB_VPI=N
  endif
  endif
  endif
  endif
endif

# 2021_06_08, -cdemarco
# These switches are reserved for use in -make-opts to control what addition compile options are
# passed to gcc and g++, respectively, and what options are passed to the linker stage and any ld calls.
CFLAGS=
CXXFLAGS=
LDFLAGS=

build_with_pcre64=0
ifneq (,$(or $(findstring 1,${mode_64bit}),$(findstring 64-bit,${shell file -L $(SNAPSHOT_DIR)/lib_vpi.so})))
  build_with_pcre64=1
else
ifeq (ALL,${CDS_AUTO_64BIT})
  build_with_pcre64=1
endif
endif

ifeq (1,${build_with_pcre64})
    PCRE_INCLUDE=$(PCRE64)/include
    PCRE_LIB=$(PCRE64)/lib
    VPI_CFLAGS=-fPIC
else
    PCRE_INCLUDE=$(PCRE32)/include
    PCRE_LIB=$(PCRE32)/lib
    VPI_CFLAGS=-m32 -fPIC
endif

ifeq (,$(VPI_SV_COMP_OPTS))
  VPI_SV_COMP_OPTS = +define+USE_XCELIUM
endif

VPI_C_COMP_OPTS=
ifneq (,$(findstring USE_XCELIUM,$(VPI_SV_COMP_OPTS)))
  VPI_C_COMP_OPTS += -DUSE_XCELIUM
endif

# 2021_04_06, -cdemarco (see NOTE_2)
ifeq ($(REDEFINE_ASSERTION_CONTROL),Y)
  VPI_C_COMP_OPTS += -DREDEFINE_ASSERTION_CONTROL
endif

# 2021_07_16, -cdemarco (see NOTE_4)
ifeq ($(RANDOM_CALL_INVOKES_OBJ_RANDOMIZE),Y)
  VPI_C_COMP_OPTS += -DRANDOM_CALL_INVOKES_OBJ_RANDOMIZE
endif

ifeq ($(RANDOM_CALL_INVOKES_STATIC_ERROR),Y)
  VPI_C_COMP_OPTS += -DRANDOM_CALL_INVOKES_STATIC_ERROR
endif

ifeq ($(RANDOM_CALL_INVOKES_DYNAMIC_ERROR),Y)
  VPI_C_COMP_OPTS += -DRANDOM_CALL_INVOKES_DYNAMIC_ERROR
endif

ifeq ($(REDEFINE_RANDOM_CALL),Y)
  VPI_C_COMP_OPTS += -DREDEFINE_RANDOM_CALL
endif

vpi_debug=
ifneq (,$(or $(findstring dpi,$(vpi_debug)),$(findstring all,$(vpi_debug)),$(findstring 1,$(vpi_debug))))
  VPI_C_COMP_OPTS += -DCRUS_DPI_DEBUG
endif
ifneq (,$(or $(findstring regex,$(vpi_debug)),$(findstring all,$(vpi_debug)),$(findstring 1,$(vpi_debug))))
  VPI_C_COMP_OPTS += -DCRUS_REGEX_DEBUG
endif
ifneq (,$(or $(findstring sva,$(vpi_debug)),$(findstring all,$(vpi_debug)),$(findstring 1,$(vpi_debug))))
  VPI_C_COMP_OPTS += -DCRUS_ASSERTION_CONTROL_DEBUG
endif
ifneq (,$(or $(findstring mmap,$(vpi_debug)),$(findstring all,$(vpi_debug)),$(findstring 1,$(vpi_debug))))
  VPI_C_COMP_OPTS += -DCRUS_ASSERTION_CONTROL_MMAP_DEBUG
endif

# if vpi_debug= is an empty string, then compile the debug-printing macros such that do not expand to any code,
# in order to reduce to the greatest extent possible any overhead associated with code related to vpi_printf
# calls from the VPI implementations in the C-layer.
ifeq (,$(vpi_debug))
  VPI_C_COMP_OPTS += -DCRUS_VPI_NO_PRINTS
endif
#ifneq (,$(or $(findstring none,$(vpi_debug)),$(findstring 0,$(vpi_debug))))
#  VPI_C_COMP_OPTS += -DCRUS_VPI_NO_PRINTS
#endif

PREV_LD_LIB_PATH:=$(LD_LIBRARY_PATH)
LD_LIBRARY_PATH=$(PREV_LD_LIB_PATH):$(PCRE_LIB)
# 2018_11_10, -cdemarco (see NOTE_1)

VPI_LOAD_OPTS =
ifeq ($(ENABLE_LIB_VPI),Y)
  ifeq ($(ENABLE_CRUS_DPI),Y)
    VPI_LOAD_OPTS += -sv_lib $(SNAPSHOT_DIR)/lib_vpi.so -loadvpi $(SNAPSHOT_DIR)/lib_vpi.so:dpiC_register_systf
  else
    VPI_LOAD_OPTS += -sv_lib $(SNAPSHOT_DIR)/lib_vpi.so -loadvpi $(SNAPSHOT_DIR)/lib_vpi.so
  endif
endif
VPI_SV_COMP_OPTS += $(VPI_LOAD_OPTS)
VPI_SV_SIM_OPTS += $(VPI_LOAD_OPTS)

# add the needed defines for DPI-related collateral
ifeq ($(ENABLE_CRUS_DPI),Y)
  VPI_SV_COMP_OPTS += +define+CRUS_DPI_DPI
endif
ifeq ($(ENABLE_CRUS_REGEX),Y)
  VPI_SV_COMP_OPTS += +define+CRUS_REGEX_DPI
endif
ifeq ($(ENABLE_SVA_CONTROL),Y)
  VPI_SV_COMP_OPTS += +define+CRUS_ASSERTION_CONTROL_DPI
endif
ifeq ($(ENABLE_SIGNAL_HANDLER),Y)
  VPI_SV_COMP_OPTS += +define+CRUS_SIGNAL_HANDLER_DPI
endif

# add the needed additional top scopes for DPI-related collateral
VPI_TOPS=
ifeq ($(ENABLE_CRUS_DPI),Y)
   VPI_TOPS += -top crus_dpi_top
endif
ifeq ($(ENABLE_SVA_CONTROL),Y)
   VPI_TOPS += -top crus_assertion_control_top
endif
ifeq ($(ENABLE_SIGNAL_HANDLER),Y)
   VPI_TOPS += -top crus_signal_handler_top
endif

ADDITIONAL_TOPS += $(VPI_TOPS)

# 2021_04_13, -cdemarco (see NOTE_3)
COMPILE_ONLY_LIB_VPI = lib_vpi
SIM_ONLY_LIB_VPI = lib_vpi
ifeq ($(single_test),0)
  SIM_ONLY_LIB_VPI = link_vpi
endif

# ----------------------------------------
# 2018_11_10, -cdemarco (NOTE_1)
# ----------------------------------------
# The update to LD_LIBRARY_PATH above is needed to prevent the following runtime error:
#    xmsim: *W,NOLDPI: Unable to load ./lib_vpi.so.
#    OSDLERROR: libpcre2-8.so.0: cannot open shared object file: No such file or directory or file is not valid ELFCLASS32 library..

# ----------------------------------------
# 2021_04_06, -cdemarco (NOTE_2)
# ----------------------------------------
# This switch controls whether the VPI will redefine the $asserton/off/kill system tasks
# replacing their native implementation with a custom functionality. If these are not redefined
# then $crus_asserton/off/kill variants are implementated as well as SystemVerilog side
# macros `crus_asserton/off/kill, for alternative usage. In the latter case, the original
# functionality of $asserton/off/kill is preserved.

# ----------------------------------------
# 2021_04_13, -cdemarco (NOTE_3)
# ----------------------------------------
# single_test==0 is an indication of running in regression mode.
# In that case, we want to symbolically link to the lib_vpi.so in the appropriate snapshot
# under the build_dirs path rather than recreating the lib_vpi.so in every simulation rundir.
# For single_test, we never need to symbolically link to it, because compile/elab and
# sim happen in the same rundir. In regression mode, compiling the VPI C-code occurs only with
# the compile_only target. But in single test mode, the compiling lib_vpi occurs with both
# compile_only and sim_only in single test mode, so that we can rebuild C-code changes even if
# we don't need to recompile the SystemVerilog UVM.

# ----------------------------------------
# 2021_07_16, -cdemarco (NOTE_4)
# ----------------------------------------
# Uncomment these according to preference for how $random calls should be handled in the VPI
# implementation which overriding the native functionality. Enabling more than one of these is
# permitted.
#
# See documentation at the following Confluence URL link:
# https://docs.cirrus.com/display/VERIFA/%24random%28%29+re-implementation

