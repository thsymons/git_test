# VPI setup for SVA control utility

# 2021_04_13, -cdemarco (see NOTE_1)
link_vpi:
	@echo "RUNDIR=$(RUNDIR)";
	@echo "SNAPSHOT_DIR=$(SNAPSHOT_DIR)";
ifeq ($(ENABLE_LIB_VPI),Y)
ifeq ($(single_test),0)
	@if (!([ -e $(RUNDIR)/lib_vpi.so ]) || (([ -e $(RUNDIR)/lib_vpi.so ]) && ([ -L $(RUNDIR)/lib_vpi.so ]))); then\
	  echo "make symlink to VPI: $(RUNDIR)/lib_vpi.so -> $(SNAPSHOT_DIR)/lib_vpi.so";\
	  ln -sf $(SNAPSHOT_DIR)/lib_vpi.so $(RUNDIR);\
	else\
	  echo "skip symlink to lib_vpi.so";\
	fi
endif
endif

ifeq ($(XCELIUM),Y)
  CDNS_SIMULATOR_ROOT=$(shell xmroot)
else
  CDNS_SIMULATOR_ROOT=$(shell ncroot)
endif

CDNS_SIMULATOR_INCLUDE=$(CDNS_SIMULATOR_ROOT)/tools/include

# 2020_11_13, -cdemarco
# different versions of xcelium in use on projects (eg- 18.03.001, 19.09.001, 20.09.001)
# ship with different versions of GCC/GPP, so check what is available instead of hard-coding
# a path that might fail to exist on a particular version.
GCC=
GPP=
LD=
AR=
ifneq ($(wildcard $(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.1),)
  GCC=$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.1/bin/gcc
  GPP=$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.1/bin/g++
  LD =$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.1/bin/ld
  AR =$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.1/bin/ar
else
ifneq ($(wildcard $(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.8),)
  GCC=$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.8/bin/gcc
  GPP=$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.8/bin/g++
  LD =$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.8/bin/ld
  AR =$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/4.8/bin/ar
else
ifneq ($(wildcard $(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/6.3),)
  GCC=$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/6.3/bin/gcc
  GPP=$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/6.3/bin/g++
  LD =$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/6.3/bin/ld
  AR =$(CDNS_SIMULATOR_ROOT)/tools.lnx86/cdsgcc/gcc/6.3/bin/ar
endif
endif
endif

ifneq (,$(CFLAGS))
ifeq (,$(CXXFLAGS))
  CXXFLAGS += $(CFLAGS)
endif
endif

CRUS_LIB_VPI_SO=
ifeq ($(ENABLE_LIB_VPI),Y)
  CRUS_LIB_VPI_SO=lib_vpi.so
endif

CRUS_DPI_OBJ=
CRUS_VLOG_STARTUP_OBJ=
ifeq ($(ENABLE_CRUS_DPI),Y)
  CRUS_DPI_OBJ = crus_dpi.o
  CRUS_VLOG_STARTUP_OBJ = crus_vlog_startup.o
endif

CRUS_REGEX_OBJ=
PCRE_LIB_LINKER_OPT=
ifeq ($(ENABLE_CRUS_REGEX),Y)
  CRUS_REGEX_OBJ = crus_regex.o
  PCRE_LIB_LINKER_OPT= -L$(PCRE_LIB) -lpcre2-8
  ENABLE_CRUS_DPI=Y
endif

CRUS_ASSERTION_CONTROL_OBJ=
CRUS_ASSERTION_CONTROL_MODULE_MAP_OBJ=
ifeq ($(ENABLE_SVA_CONTROL),Y)
  CRUS_ASSERTION_CONTROL_OBJ = crus_assertion_control.o
  CRUS_ASSERTION_CONTROL_MODULE_MAP_OBJ = crus_assertion_control_module_map.o
  ENABLE_CRUS_REGEX=Y
  ENABLE_CRUS_DPI=Y
endif

CRUS_SIGNAL_HANDLER_OBJ=
ifeq ($(ENABLE_SIGNAL_HANDLER),Y)
  CRUS_SIGNAL_HANDLER_OBJ = crus_signal_handler.o
endif

VIP_PATH = $(WORK)

CRUS_DPI_DIR              =$(VIP_PATH)/vip/crus_dpi_pkg/src/sv
CRUS_REGEX_DIR            =$(VIP_PATH)/vip/crus_regex_pkg/src/sv
CRUS_ASSERTION_CONTROL_DIR=$(VIP_PATH)/vip/crus_assertion_control_pkg/src/sv
CRUS_SIGNAL_HALDER_DIR    =$(VIP_PATH)/vip/crus_signal_handler_pkg/src/sv

# VPI_C_COMP_OPTS expansions to include defines indicating support for each VPI component to the
# compilation of all components.
ifeq ($(ENABLE_CRUS_DPI),Y)
  VPI_C_COMP_OPTS += -DCRUS_DPI_DPI
endif

ifeq ($(ENABLE_CRUS_REGEX),Y)
  VPI_C_COMP_OPTS += -DCRUS_REGEX_DPI -DUSE_LIBPCRE
endif

ifeq ($(ENABLE_SVA_CONTROL),Y)
  VPI_C_COMP_OPTS += -DCRUS_ASSERTION_CONTROL_DPI
endif

ifeq ($(ENABLE_SIGNAL_HANDLER),Y)
  VPI_C_COMP_OPTS += -DCRUS_SIGNAL_HANDLER_DPI
endif

lib_vpi: $(CRUS_LIB_VPI_SO)

$(CRUS_LIB_VPI_SO): $(CRUS_VLOG_STARTUP_OBJ) $(CRUS_DPI_OBJ) $(CRUS_REGEX_OBJ) $(CRUS_ASSERTION_CONTROL_OBJ) $(CRUS_ASSERTION_CONTROL_MODULE_MAP_OBJ) $(CRUS_SIGNAL_HANDLER_OBJ)
	$(GPP) ${VPI_CFLAGS} -shared -o $(CRUS_LIB_VPI_SO) $(CRUS_VLOG_STARTUP_OBJ) $(CRUS_DPI_OBJ) $(CRUS_REGEX_OBJ) $(CRUS_ASSERTION_CONTROL_OBJ) $(CRUS_ASSERTION_CONTROL_MODULE_MAP_OBJ) $(CRUS_SIGNAL_HANDLER_OBJ) $(PCRE_LIB_LINKER_OPT) $(LDFLAGS)

ifeq ($(ENABLE_CRUS_DPI),Y)
$(CRUS_VLOG_STARTUP_OBJ): $(CRUS_DPI_DIR)/crus_vlog_startup.c
	$(GCC) ${VPI_CFLAGS} $(CFLAGS) -c $(CRUS_DPI_DIR)/crus_vlog_startup.c -o $(CRUS_VLOG_STARTUP_OBJ) -I$(CDNS_SIMULATOR_INCLUDE)

$(CRUS_DPI_OBJ): $(CRUS_DPI_DIR)/crus_dpi.c
	$(GPP) ${VPI_CFLAGS} -Wno-write-strings $(CXXFLAGS) -c $(CRUS_DPI_DIR)/crus_dpi.c -o $(CRUS_DPI_OBJ) -I$(CDNS_SIMULATOR_INCLUDE) $(VPI_C_COMP_OPTS)
endif

ifeq ($(ENABLE_CRUS_REGEX),Y)
$(CRUS_REGEX_OBJ): $(CRUS_REGEX_DIR)/crus_regex.c
	$(GPP) ${VPI_CFLAGS} -Wno-write-strings $(CXXFLAGS) -c $(CRUS_REGEX_DIR)/crus_regex.c -o $(CRUS_REGEX_OBJ) -I$(CDNS_SIMULATOR_INCLUDE) -I$(CRUS_DPI_DIR) -I$(PCRE_INCLUDE) $(VPI_C_COMP_OPTS)
endif

ifeq ($(ENABLE_SVA_CONTROL),Y)
$(CRUS_ASSERTION_CONTROL_OBJ): $(CRUS_ASSERTION_CONTROL_DIR)/crus_assertion_control.c
	$(GPP) ${VPI_CFLAGS} -Wno-write-strings $(CXXFLAGS) -c $(CRUS_ASSERTION_CONTROL_DIR)/crus_assertion_control.c -o $(CRUS_ASSERTION_CONTROL_OBJ) -I$(CDNS_SIMULATOR_INCLUDE) -I$(CRUS_DPI_DIR) $(VPI_C_COMP_OPTS)

$(CRUS_ASSERTION_CONTROL_MODULE_MAP_OBJ): $(CRUS_ASSERTION_CONTROL_DIR)/crus_assertion_control_module_map.c
	$(GPP) ${VPI_CFLAGS} -Wno-write-strings $(CXXFLAGS) -c $(CRUS_ASSERTION_CONTROL_DIR)/crus_assertion_control_module_map.c -o $(CRUS_ASSERTION_CONTROL_MODULE_MAP_OBJ) -I$(CDNS_SIMULATOR_INCLUDE) -I$(CRUS_DPI_DIR) $(VPI_C_COMP_OPTS)
endif

ifeq ($(ENABLE_SIGNAL_HANDLER),Y)
$(CRUS_SIGNAL_HANDLER_OBJ): $(CRUS_SIGNAL_HALDER_DIR)/crus_signal_handler.c
	$(GPP) ${VPI_CFLAGS} -Wno-write-strings $(CXXFLAGS) -c $(CRUS_SIGNAL_HALDER_DIR)/crus_signal_handler.c -o $(CRUS_SIGNAL_HANDLER_OBJ) -I$(CDNS_SIMULATOR_INCLUDE) -I$(CRUS_DPI_DIR) $(VPI_C_COMP_OPTS)
endif

VPI_PHONY_TARGETS += lib_vpi link_vpi print_vpi

VPI_OBJ_FILES += $(CRUS_VLOG_STARTUP_OBJ) $(CRUS_DPI_OBJ) $(CRUS_REGEX_OBJ) $(CRUS_ASSERTION_CONTROL_OBJ) $(CRUS_ASSERTION_CONTROL_MODULE_MAP_OBJ) $(CRUS_SIGNAL_HANDLER_OBJ)
VPI_OBJ_FILES += $(CRUS_LIB_VPI_SO)

# to print individual variables for debug
print_%:
	@echo '$*=$($*)'

# to print a pre-determined list for debug
print_vpi:
	@echo "------------------------------------------------------------------------"
	@echo "DUT_ONLY                           = ${DUT_ONLY}"
	@echo "ENABLE_LIB_VPI                     = ${ENABLE_LIB_VPI}"
	@echo "ENABLE_SVA_CONTROL                 = ${ENABLE_SVA_CONTROL}"
	@echo "ENABLE_CRUS_REGEX                  = ${ENABLE_CRUS_REGEX}"
	@echo "ENABLE_CRUS_DPI                    = ${ENABLE_CRUS_DPI}"
	@echo "ENABLE_SIGNAL_HANDLER              = ${ENABLE_SIGNAL_HANDLER}"
	@echo "REDEFINE_ASSERTION_CONTROL         = ${REDEFINE_ASSERTION_CONTROL}"
	@echo "------------------------------------------------------------------------"
	@echo "RANDOM_CALL_INVOKES_OBJ_RANDOMIZE  = ${RANDOM_CALL_INVOKES_OBJ_RANDOMIZE}"
	@echo "RANDOM_CALL_INVOKES_STATIC_ERROR   = ${RANDOM_CALL_INVOKES_STATIC_ERROR}"
	@echo "RANDOM_CALL_INVOKES_DYNAMIC_ERROR  = ${RANDOM_CALL_INVOKES_DYNAMIC_ERROR}"
	@echo "REDEFINE_RANDOM_CALL               = ${REDEFINE_RANDOM_CALL}"
	@echo "------------------------------------------------------------------------"
	@echo "PCRE_INCLUDE                       = ${PCRE_INCLUDE}"
	@echo "PCRE_LIB                           = ${PCRE_LIB}"
	@echo "VERDI_PLI_OPTS                     = ${VERDI_PLI_OPTS}"
	@echo "VPI_LOAD_OPTS                      = ${VPI_LOAD_OPTS}"
	@echo "VPI_SV_COMP_OPTS                   = ${VPI_SV_COMP_OPTS}"
	@echo "VPI_C_COMP_OPTS                    = ${VPI_C_COMP_OPTS}"
	@echo "VPI_CFLAGS                         = ${VPI_CFLAGS}"
	@echo "VPI_TOPS                           = ${VPI_TOPS}"
	@echo "GCC                                = ${GCC}"
	@echo "GPP                                = ${GPP}"
	@echo "CFLAGS                             = ${CFLAGS}"
	@echo "CXXFLAGS                           = ${CXXFLAGS}"
	@echo "LDFLAGS                            = ${LDFLAGS}"
	@echo "------------------------------------------------------------------------"

clean_vpi:
	rm -f $(VPI_OBJ_FILES)

# ----------------------------------------
# 2021_04_13, -cdemarco (NOTE_1)
# ----------------------------------------
# single_test==0 is an indication of running in regression mode.
# In that case, we want to symbolically link to the lib_vpi.so in the appropriate snapshot
# under the build_dirs path rather than recreating the lib_vpi.so in every simulation rundir.
# For single_test, we never need to symbolically link to it, because compile/elab and
# sim happen in the same rundir.
