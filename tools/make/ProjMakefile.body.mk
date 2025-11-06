##########################
## Project Make body begin
##########################

# use undefine instead of unexport. undefine works in bash and csh
undefine CDS_AUTO_64BIT

# Signals file for wave viewer
ifneq ($(SIGNALS_FILE),)
  ifneq ($(wildcard $(SIGNALS_FILE)),)
    SIGNALS_FILE_CADENCE = -input $(SIGNALS_FILE)
    SIGNALS_FILE_VDEBUG = -restore $(SIGNALS_FILE)
  endif
endif

include $(DEMO)/tools/make/ms.body.mk

ifneq ($(DUT_ONLY),Y)
  ifeq ($(ms),1)
    TB_BOM_CONFIG = compile_uvmtb_ms
  else
    TB_BOM_CONFIG = compile_uvmtb
  endif
else
  TB_BOM_CONFIG = compile_dut_only_tb
endif

gen_filelist :
ifneq ($(SKIP_BOM),Y)
  ifneq ($(formal),1)
	  bom $(PROJ)/demo -c $(TB_BOM_CONFIG)  > $(TB_FILE_LIST)
  endif
endif

 :
ifneq ($(SKIP_BOM),Y)
  ifeq ($(gatesim),0)
    ifeq ($(ms),1)
	    $(info ## MS)
	    bom $(PROJ) -c compile_ms > $(DUT_FILE_LIST)
	    @echo -F $(SIM_NET_DIR)/netlist.f >> $(DUT_FILE_LIST)
    else
	    bom $(PROJ)/demo -c compile_demo> $(DUT_FILE_LIST)
    endif
  else
    ifeq ($(GATESIM_PWR_AWARE),Y)
	    bom $(PROJ) -c compile_gate_pwr_uvmtb > $(GATE_FILE_LIST)
    else
	    bom $(PROJ) -c compile_gate_uvmtb > $(GATE_FILE_LIST)
    endif
  endif
endif

run : compile sim_only

ifeq ($(LOAD_DBS),Y)
  COMBINED_RUN_TARGETS = combined_run_only
else
  COMBINED_RUN_TARGETS = gen_filelist  netlist gen_compsim_warnings $(COMPILE_ONLY_LIB_VPI) combined_run_only put_waves_debug_files_in_rundir_if_running_with_waves
endif
combined_run : $(COMBINED_RUN_TARGETS)

# a quick single run in one step for gui
combined_run_only:
	rm -f combined.args
	echo "$(SINGLE_RUN_OPTS)" > combined.args
	mkdir -p libdir
	xrun $(SINGLE_RUN_OPTS) $(SIM_RUN)

COMPILE_TARGETS = gen_filelist  netlist gen_comp_warnings compile_only
compile : $(COMPILE_TARGETS)

compile_only :  $(COMPILE_ONLY_LIB_VPI)
	echo "LIB_VPI: $(COMPILE_ONLY_LIB_VPI)"
	rm -f comp.args
	@echo "$(COMP_OPTS)" > comp.args
	mkdir -p libdir
	xrun $(COMP_OPTS)

compile_UNL : clean gen_filelist
	@echo xrun $(COMP_OPTS)

# 2020_08_18, -cdemarco
# Use the user-defined signal SIGUSR1 to send the terminate request for Jobman timeout when we're using the
# signal_handler package. This is so that there can be strict association between the Jobman timeout event
# and the signal we used to trigger it. This way, SIGTERM can remain disassociated and not explictly handler
# as a general-purpose termination event (such as would occur with with a "kill PID" without the UVM-TB
# regarding it as occurring due to a Jobman timeout event, which it generally would not be.
# If not using the signal_handler package, then let /usr/bin/timeout use SIGTERM as usual.
#

WAVES_DEBUG_FILES = $(wildcard $(WAVES_DIR)/*.svcf $(WAVES_DIR)/*.rc)

put_waves_debug_files_in_rundir_if_running_with_waves:
ifneq (,$(findstring tcl,$(WAVES_OPTS)))
	$(foreach file, $(WAVES_DEBUG_FILES), if [ ! -f $(RUNDIR)/$(notdir $(file)) ]; then ln -s $(file) $(RUNDIR)/$(notdir $(file)); fi;)
endif

rand_init:
  ifneq (,$(RAND_INIT_LIST))
#$(file >rand_init.txt) $(foreach x,$(RAND_INIT_LIST),$(file >>rand_init.txt,$(subst =, ,$x)))
	rand_init.py rand_init.txt $(RAND_INIT_LIST)
	cat $(DEMO)/tools/make/rand_init_override.txt >>rand_init.txt
endif

SIM_TARGETS = cp_amsbind rand_init sim_only_xrun
sim_only:  gen_sim_warnings $(SIM_TARGETS) put_waves_debug_files_in_rundir_if_running_with_waves

sim_only_xrun: $(SIM_ONLY_LIB_VPI)
ifdef $(LSB_JOBID)
	echo JOBID=$(LSB_JOBID)
endif
	rm -f xmsim.args
	@echo "$(SIM_OPTS) $(SIM_RUN)" > xmsim.args
ifndef TIMEOUT
	xrun $(SIM_OPTS) $(SIM_RUN)
else
  ifeq ($(ENABLE_SIGNAL_HANDLER),Y)
	timeout -k 60 -s SIGUSR1 $(TIMEOUT) xrun $(SIM_OPTS) $(SIM_RUN) || ( [ $$? -eq 137 ] && touch .JOBMAN_TIMEOUT )
  else
	timeout -s 9 $(TIMEOUT) xrun $(SIM_OPTS) $(SIM_RUN) || ( [ $$? -eq 137 ] && touch .JOBMAN_TIMEOUT )
  endif
endif

# Standalone target to generate a DCP test case package to send a full sim run to Cadenc
# Just use same jobman command, but add -T dcp to run sim and create DCP package
dcp: $(COMBINED_RUN_TARGETS)
	@echo "$(SINGLE_RUN_OPTS) -run" > $(RUNDIR)/dcp_opts.f
	sed -i "s/'/\"/g" -i $(RUNDIR)/dcp_opts.f
	SNAPSHOT_DIR=$(DBS_PATH) dcp -capture " xrun -f $(RUNDIR)/dcp_opts.f "

TB_NAME = $(PROJ)
ifneq ($(unit_tb_name),"UNDEF")
# Support sub-testbench
  TB_NAME = $(unit_tb_name)
endif

# For Jasper jobs run through jobman
user_job:
	@rm -f sim.log $(TB_NAME)_elaboration.log
	touch $(TB_NAME)_elaboration.log
	tee_pipe.sh sim.log $(USER_JOB)
	@echo 'Simulation complete' >>sim.log

# For Jasper jobs run through jobman
user_compile:
	@rm -f $(TB_NAME)_elaboration.log
	touch $(TB_NAME)_elaboration.log

# synonym
rerun: sim_only

formal_run : formal_only

formal_only:
	$(JG) -tcl $(JOBMAN_BIN_DIR)/jg_fv.tcl

# Modify dut filelist to remove things that make Verdi sad...
fix_verdi:
ifneq ($(wildcard $(RUNDIR)/waves.fsdb),)
	sed -E 's/\*\.(sv|v)//g' $(DUT_FILE_LIST) > verdi_dut.f
	$(eval CMD := $(VERDI_OPTS) $(COMP_OPTS))
	$(eval VERDI_CMD := $(subst $(DUT_FILE_LIST),verdi_dut.f,$(CMD)))
endif

# open wave viewer - either Verdi or SimVision, depending on file type found
waves:
ifneq ($(wildcard $(RUNDIR)/waves.fsdb),)
	-vericom $(VERICOM_OPTS) > /dev/null
	@echo "Verdi compile log: verdiLog/compiler.log"
	verdi $(VERDI_OPTS) &
else ifneq ($(wildcard $(RUNDIR)/ida.db),)
	verisium -debug -64bit -title $(notdir $(RUNDIR)) $(SIGNALS_FILE_VDEBUG) -db $(RUNDIR)/ida.db &
else ifneq ($(wildcard $(RUNDIR)/waves.shm),)
	simvision -64bit -title $(notdir $(RUNDIR)) $(SIGNALS_FILE_CADENCE) $(RUNDIR)/waves.shm &
else
	echo 'ERROR: ******** No wavefile found *******'
endif

verdi: vericom
	verdi $(VERDI_OPTS) &

# Compile Verdi only.  Useful for debugging Verdi issues.
vericom:
ifneq ($(wildcard $(RUNDIR)/waves.fsdb),)
	-vericom $(VERICOM_OPTS) > /dev/null
	@echo "Verdi compile log: verdiLog/compiler.log"
endif

cadence:
ifneq ($(wildcard $(RUNDIR)/waves.shm),)
	simvision -64bit -title $(notdir $(RUNDIR)) $(SIGNALS_FILE_CADENCE) $(RUNDIR)/waves.shm &
endif

simvision: cadence
simvisn: cadence

vdebug:
ifneq ($(wildcard $(RUNDIR)/ida.db),)
	verisium -debug -64bit -title $(notdir $(RUNDIR)) $(SIGNALS_FILE_VDEBUG) -db $(RUNDIR)/ida.db &
else ifneq ($(wildcard $(RUNDIR)/waves.shm),)
	verisium -debug $(MODE_64_OPTS) -title $(notdir $(RUNDIR)) $(SIGNALS_FILE_VDEBUG) -wave_db $(RUNDIR)/waves.shm &
endif

indago: vdebug
verisium: vdebug

# Convert simvision/indago waves to VCD
shm2vcd:
  ifneq ($(wildcard ida.db/ida.shm/ida.trn),)
	  simvisdbutil -64bit ida.db/ida.shm/ida.trn -vcd -output waves.vcd
  else
	  simvisdbutil -64bit waves.shm/waves.trn -vcd -output waves.vcd
  endif

# Launch coverage GUI for sim
imc:
ifneq ($(wildcard cov_work/scope/test_sv1),)
	imc -load cov_work/scope/test_sv1 &
else
	imc &
endif

# Launch profiler
xprof:
	cd $(RUNDIR); xprof -load xprof_report_dir/prof_cpu/prof_db

# 2023_06_28, -cdemarco (see NOTE_on_tb_lint_files_not_listed_by_bom)
run_tb_lint:
	verissimo_launch.rb \
          --rules            $(TB_LINT_RULESET) \
	  --result_dir       $(RUNDIR) \
	  --add_custom_cmd   "$(DEMO)/tb/base/tb_top.sv $(DEMO)/tb/base/demo_instance.sv -v $(WORK)/chip/dv_dev_tb/netlist/top/config_sv/netlist.vams" \
          --add_raw_switches "-include_html_code -heap_size 8G -fail_on_severity error -dead_code" \
          --compile_waivers  $(DEMO)/tools/verissimo/compile_waivers.xml \
          --lint_waivers     $(DEMO)/tools/verissimo/lint_waivers.xml \
	@echo "Results in $(RUNDIR)/sim.log"

# VERIAT-1392: Add deadcode rule setup to the DEV_TB
run_tb_lint_deadcode:
	verissimo_launch.rb --compile_waivers $(DEMO)/tools/verissimo/compile_waivers.xml --lint_waivers $(DEMO)/tools/verissimo/lint_waivers.xml \
     --add_raw_switches="-include_html_code -dead_code" --result_dir=.

# Set EDITOR if not already set
ifeq ($(EDITOR),)
  EDITOR = gvim
endif

# Open sim log for current sim from jobman (-T log)
log:
	$(EDITOR) $(RUNDIR)/sim.log

# Open elaboration log for current sim from jobman (-T log)
elab:
	$(EDITOR) $(RUNDIR)/$(TB_NAME)_elaboration.log

# Open tkr logs for current sim from jobman (-T log)
tkr:
	$(EDITOR) $(RUNDIR)/*.tkr

# Dump full path to results directory
get_resultsdir:
	@echo "resultsdir=$(abspath .)"

# Display results directory for current sim from jobman (-T ls)
ls:
	ls -al $(RUNDIR)

# Display source files lists (.f files) for current sim from jobman (-T flist)
flist:
	$(EDITOR) $(RUNDIR)/*.f

# Execute defined after-sim script
postsim:
	$(AFTER_SCRIPT)

# find testname:  from +seq option, C_FIRMWARE_TEST or UVM_TESTNAME
TESTNAME = $(word 1, $(filter-out +seq, $(subst =, ,$(filter +seq=%, $(SINGLE_RUN_OPTS)))))
ifeq ($(TESTNAME),)
  ifneq ($(origin C_FIRMWARE_TEST),undefined)
    TESTNAME = $(C_FIRMWARE_TEST).c
  else
    TESTNAME = $(word 1, $(filter-out +UVM_TESTNAME, $(subst =, ,$(filter +UVM_TESTNAME=%, $(SINGLE_RUN_OPTS)))))
  endif
endif

# Open test source file for current sim from jobman (-T test)
test:
	cd $(WORK); $(EDITOR) -t $(TESTNAME)

ipq_int : $(LEC) IPQ_OPTS="$(SIM_GUI_OPTS) $(IPQ_OPTS)"
ipq :
	$(LEC) $(IPQ_OPTS)

iev_int : $(IEV) IEV_OPTS="$(IEV_GUI_OPTS) $(IEV_OPTS)"
iev :
	$(IEV) $(IEV_OPTS)

# 2020_11_17, -cdemarco
# Targets related to building lib_vpi.so are included from vpi.body.mk.
# Placed at about the point at which the previous code was positioned before moved into this include file.
# The adjustment of VPI-related make targets for DUT_ONLY=Y is moved into the include file.
include $(DEMO)/tools/make/vpi.body.mk

.PHONY: $(VPI_PHONY_TARGETS)

clean:
	@echo "clean> JOBMAN_FULL_CLEAN=$(JOBMAN_FULL_CLEAN)"
	@echo "clean> JOBMAN_CUSTOM_CLEAN=$(JOBMAN_CUSTOM_CLEAN)"
ifneq ($(JOBMAN_CUSTOM_CLEAN),)
	@echo "Using JOBMAN_CUSTOM_CLEAN to clean results directory"
	$(JOBMAN_CUSTOM_CLEAN)
else ifeq ($(JOBMAN_FULL_CLEAN),Y)
	@echo "Full clean requested with JOBMAN_FULL_CLEAN=Y"
	-find $(RUNDIR)/ -mindepth 1 -maxdepth 1 ! -iname .Makefile ! -iname jobman.json | xargs rm -fr
else
	-find $(RUNDIR)/ -maxdepth 1 -type f \( -iname "*" ! -iname ".Makefile" ! -iname "jobman.json" \) -delete
	-rm -rf $(RUNDIR)/INCA_libs
	-rm -rf $(RUNDIR)/cov_work
	-rm -rf $(RUNDIR)/matlab_check_*
	-rm -f $(VPI_OBJ_FILES)
endif

# For jobman testing
verify:
	@echo "comp-opts: $(COMP_OPTS)"
	@echo "sim-opts: $(SIM_OPTS)"

# 2023_06_28, -cdemarco
# The following is the Verissimo TB-lint target called by $WORK/Rakefile
# eg- rake -B tb_lint
RUN_TB_LINT = $(UVM_TB_DIR)/tools/verissimo/bin/run_tb_lint.py
TB_LINT_OPTS=
tb_lint:
	$(RUN_TB_LINT) -r $(RUNDIR_ABS_PATH) $(TB_LINT_OPTS) --jobman

#	$(RUN_TB_LINT) -r $(RUNDIR_ABS_PATH) --progress --debug

check_modeldir :
	failhere
ifeq ($(compile_64bit),1)
ifeq ($(mode_64bit),0)
ifeq ($(gatesim),0)
	echo "FAIL"
else
	echo "PASS"
endif
else
	echo "PASS"
endif
else
ifeq ($(mode_64bit),0)
ifeq ($(gatesim),1)
	echo "FAIL"
else
	echo "PASS"
endif
else
	echo "FAIL"
endif
endif

########################
## Project Make body end
########################

# ----------------------------------------
# 2023_06_28, -cdemarco (NOTE_on_tb_lint_files_not_listed_by_bom)
# ----------------------------------------
# top level files like tb_top.sv and demo_instance.sv (for chip-TB) or sys_tb_top, demo_sys_instance.sv,
# and demo_instance.sv (for sys-TB) need to be added into the verissimo launch call, since those are not listed
# out to *.f by the BOM calls. The filenames in the --add_custom_cmd need to be adjusted after testbench deployment
# to accommodate those files used for that project.

#	@echo "RUNDIR=$(RUNDIR)"
#	@echo "RUNDIR_ABS_PATH=$(RUNDIR_ABS_PATH)"
#	rake -f $(WORK)/Rakefile -B tb_lint RUNDIR=$(RUNDIR_ABS_PATH) $(TB_LINT_OPTS)
#	$(shell $(RUN_TB_LINT) -r $(RUNDIR_ABS_PATH) --progress --debug)
